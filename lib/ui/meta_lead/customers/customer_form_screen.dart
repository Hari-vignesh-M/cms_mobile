import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/toast_widget/app_toast.dart';
import 'package:cms/common_widgets/widgets/common_state_widgets.dart';
import 'package:cms/common_widgets/widgets/form_kit.dart';
import 'package:cms/data/models/crm_customer/crm_customer_model.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/ui/meta_lead/customers/customer_form_sections.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/viewModel/crm_customer_view_model/crm_customer_viewmodel.dart';
import 'package:cms/viewModel/crm_lead_view_model/crm_lead_viewmodel.dart';

/// Create, edit, or (with [leadId]) "Convert into customer": prefilled from
/// the lead exactly as the web does. Same sections as the web form:
/// personal, business, company, addresses, documents, products, communication.
class CustomerFormScreen extends StatefulWidget {
  const CustomerFormScreen({super.key, this.customerId, this.leadId});

  final int? customerId;
  final int? leadId;

  @override
  State<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends State<CustomerFormScreen> {
  final _key = GlobalKey<FormState>();
  CustomerDraft? _draft;
  bool _missing = false;

  late final _name = TextEditingController();
  late final _company = TextEditingController();
  late final _phone = TextEditingController();
  late final _alt = TextEditingController();
  late final _email = TextEditingController();
  late final _pan = TextEditingController();
  late final _aadhar = TextEditingController();
  late final _gst = TextEditingController();
  late final _contact = TextEditingController();

  List<TextEditingController> get _all => [
    _name,
    _company,
    _phone,
    _alt,
    _email,
    _pan,
    _aadhar,
    _gst,
    _contact,
  ];

  bool get _convert => widget.leadId != null;
  bool get _create => widget.customerId == null;

  bool _fetching = false;
  Customer? _existing;
  bool _noMatch = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final cust = context.read<CrmCustomerViewModel>();
      final leads = context.read<CrmLeadViewModel>();
      cust.ensureLookups();
      leads.ensureLookups();
      if (_convert) {
        if (leads.byId(widget.leadId!) == null) await leads.load();
        final lead = leads.byId(widget.leadId!);
        if (!mounted) return;
        if (lead == null) return setState(() => _missing = true);
        final by = leads.lookups.salesPeople
            .where((p) => p.userName == lead.leadGeneratedBy)
            .firstOrNull;
        _start(CustomerDraft.fromLead(lead, convertedBy: by));
      } else if (_create) {
        _start(CustomerDraft());
      } else {
        if (cust.byId(widget.customerId!) == null) await cust.load();
        final c = cust.byId(widget.customerId!);
        if (!mounted) return;
        c == null
            ? setState(() => _missing = true)
            : _start(CustomerDraft.fromCustomer(c));
      }
    });
  }

  void _start(CustomerDraft d) {
    _name.text = d.name;
    _company.text = d.companyName;
    _phone.text = d.phone;
    _alt.text = d.altPhone;
    _email.text = d.email;
    _pan.text = d.panNo;
    _aadhar.text = d.aadharNo;
    _gst.text = d.gstNo;
    if (mounted) setState(() => _draft = d);
  }

  @override
  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
    super.dispose();
  }

  void _collect(CustomerDraft d) {
    d
      ..name = _name.text
      ..companyName = _company.text
      ..phone = _phone.text
      ..altPhone = _alt.text
      ..email = _email.text
      ..panNo = _pan.text
      ..aadharNo = _aadhar.text
      ..gstNo = _gst.text;
  }

  String get _backRoute => _convert
      ? RouterNames.leadDetailsPath('${widget.leadId}')
      : _create
      ? RouterNames.customers
      : RouterNames.customerDetailsPath('${widget.customerId}');

  /// The web's "Fetch": is there already a customer with this mobile / email?
  Future<void> _fetch() async {
    final q = _contact.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _fetching = true;
      _existing = null;
      _noMatch = false;
    });
    try {
      final c = await context.read<CrmCustomerViewModel>().lookupByContact(q);
      if (!mounted) return;
      setState(() {
        _existing = c;
        _noMatch = c == null;
      });
    } catch (e) {
      if (!mounted) return;
      AppToast.error(context, 'Could not check this contact. Try again.');
    } finally {
      if (mounted) setState(() => _fetching = false);
    }
  }

  Future<void> _save() async {
    final d = _draft!;
    _collect(d);
    if (!(_key.currentState?.validate() ?? false) || d.firstError != null) {
      AppToast.error(
        context,
        d.firstError ?? 'Please fix the highlighted fields.',
      );
      return;
    }
    final r = await context.read<CrmCustomerViewModel>().save(d);
    if (!mounted) return;
    AppToast.show(context, r.message, isError: !r.ok);
    if (!r.ok) return;
    if (_convert) {
      // The lead now belongs to a customer; refresh so it leaves the list.
      await context.read<CrmLeadViewModel>().load();
      if (!mounted) return;
      context.go(RouterNames.customers);
    } else {
      context.go(_backRoute);
    }
  }

  Future<void> _addCommunication(CustomerLookups l) async {
    final f = await showCustomerCommunicationSheet(context, lookups: l);
    if (f != null && mounted) setState(() => _draft!.followUps.add(f));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CrmCustomerViewModel>();
    final d = _draft;
    if (_missing) {
      return EmptyState(
        title: _convert ? 'Lead not found' : 'Customer not found',
        icon: Icons.search_off_rounded,
        image: null,
        action: AppButton(
          label: 'Go back',
          onPressed: () => context.go(
            _convert ? RouterNames.metaLeads : RouterNames.customers,
          ),
        ),
      );
    }
    if (d == null) return const LoadingState(message: 'Loading…');
    final l = vm.lookups;
    final digits = [FilteringTextInputFormatter.digitsOnly];
    final companyTypes = {
      for (final t in l.companyTypes) t.name,
      if (d.companyType.isNotEmpty) d.companyType,
    }.toList();

    return Form(
      key: _key,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              children: [
                if (_create && !_convert) _fetchGroup(),
                FormGroup(
                  title: d.isEdit
                      ? 'Personal · ${d.code ?? ''}'.trim()
                      : 'Personal details',
                  note: _convert
                      ? 'Prefilled from lead ${d.leadCode ?? ''}. Check the details, then create the customer.'
                      : null,
                  children: [
                    FormTextRow(
                      label: 'Client name',
                      controller: _name,
                      required: true,
                      textCapitalization: TextCapitalization.words,
                      validator: (v) => (v ?? '').trim().isEmpty
                          ? 'Customer name is required'
                          : null,
                    ),
                    FormTextRow(
                      label: 'Email ID',
                      controller: _email,
                      required: true,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) =>
                          (CustomerDraft()..email = v ?? '').emailError,
                    ),
                    FormTextRow(
                      label: 'Mobile number',
                      controller: _phone,
                      required: true,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      inputFormatters: digits,
                      validator: (v) =>
                          (CustomerDraft()..phone = v ?? '').phoneError,
                    ),
                    FormTextRow(
                      label: 'Alternate mobile number',
                      controller: _alt,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      inputFormatters: digits,
                    ),
                    if (!d.isEdit)
                      FormSelectRow<int>(
                        label: 'Converted by',
                        value:
                            l.salesPeople.any((p) => p.id == d.convertedBy?.id)
                            ? d.convertedBy!.id
                            : null,
                        noneLabel: 'Not set',
                        options: [
                          for (final p in l.salesPeople) (p.id, p.label),
                        ],
                        onChanged: (v) => setState(
                          () => d.convertedBy = l.salesPeople
                              .where((p) => p.id == v)
                              .firstOrNull,
                        ),
                      ),
                    FormSwitchRow(
                      label: 'Active customer',
                      value: d.active,
                      onChanged: (v) => setState(() => d.active = v),
                    ),
                  ],
                ),
                FormGroup(
                  title: 'Business details',
                  children: [
                    FormTextRow(
                      label: 'GST number',
                      controller: _gst,
                      maxLength: 15,
                      textCapitalization: TextCapitalization.characters,
                      validator: (v) =>
                          (CustomerDraft()..gstNo = v ?? '').gstError,
                    ),
                    FormTextRow(
                      label: 'PAN number',
                      controller: _pan,
                      maxLength: 10,
                      textCapitalization: TextCapitalization.characters,
                      validator: (v) =>
                          (CustomerDraft()..panNo = v ?? '').panError,
                    ),
                    FormTextRow(
                      label: 'Aadhaar number',
                      controller: _aadhar,
                      keyboardType: TextInputType.number,
                      maxLength: 12,
                      inputFormatters: digits,
                      validator: (v) =>
                          (CustomerDraft()..aadharNo = v ?? '').aadharError,
                    ),
                  ],
                ),
                FormGroup(
                  title: 'Company information',
                  children: [
                    FormTextRow(
                      label: 'Company name',
                      controller: _company,
                      required: true,
                      textCapitalization: TextCapitalization.words,
                      validator: (v) => (v ?? '').trim().isEmpty
                          ? 'Company name is required'
                          : null,
                    ),
                    FormSelectRow<String>(
                      label: 'Company type',
                      value: companyTypes.contains(d.companyType)
                          ? d.companyType
                          : null,
                      noneLabel: 'Not set',
                      options: [for (final t in companyTypes) (t, t)],
                      onChanged: (v) => setState(() => d.companyType = v ?? ''),
                    ),
                  ],
                ),
                for (var i = 0; i < d.addresses.length; i++)
                  AddressEditor(
                    key: ObjectKey(d.addresses[i]),
                    address: d.addresses[i],
                    index: i,
                    onRemove: i == 0
                        ? null
                        : () => setState(() => d.addresses.removeAt(i)),
                  ),
                _addButton(
                  'Add address',
                  () => setState(() => d.addresses.add(DraftAddress())),
                ),
                for (var i = 0; i < d.documents.length; i++)
                  DocumentEditor(
                    key: ObjectKey(d.documents[i]),
                    doc: d.documents[i],
                    index: i,
                    products: l.products,
                    onRemove: () => setState(() => d.documents.removeAt(i)),
                  ),
                _addButton(
                  'Add document',
                  () => setState(() => d.documents.add(DraftDocument())),
                ),
                for (var i = 0; i < d.products.length; i++)
                  CustomerProductEditor(
                    key: ValueKey('p$i-${d.products.length}'),
                    product: d.products[i],
                    index: i,
                    lookups: l,
                    onChanged: (p) => setState(() => d.products[i] = p),
                    onRemove: () => setState(() => d.products.removeAt(i)),
                  ),
                _addButton(
                  'Add product',
                  l.products.isEmpty
                      ? null
                      : () => setState(
                          () => d.products.add(
                            CustomerProduct(
                              productId: l.products.first.id,
                              productName: l.products.first.name,
                              status: 'Active',
                            ),
                          ),
                        ),
                ),
                if (d.followUps.isNotEmpty)
                  FormGroup(
                    title: 'Communication',
                    children: [
                      for (final f in d.followUps) _communicationTile(f, l),
                    ],
                  ),
                _addButton('Add communication', () => _addCommunication(l)),
                const SizedBox(height: 8),
              ],
            ),
          ),
          FormFooter(
            label: d.isEdit ? 'Save changes' : 'Create customer',
            loading: vm.saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }

  Widget _addButton(String label, VoidCallback? onTap) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: AppOutlineButton(
      label: label,
      icon: Icons.add_rounded,
      expand: true,
      onPressed: onTap,
    ),
  );

  Widget _fetchGroup() => FormGroup(
    title: 'Check if already a customer',
    children: [
      Row(
        children: [
          Expanded(
            child: FormTextRow(
              label: 'Mobile or email',
              controller: _contact,
              keyboardType: TextInputType.emailAddress,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: _fetching ? null : _fetch,
              child: _fetching
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Fetch'),
            ),
          ),
        ],
      ),
      if (_existing != null)
        ListTile(
          leading: const Icon(
            Icons.info_outline_rounded,
            color: AppColorData.warning,
          ),
          title: Text('${_existing!.name} already exists'),
          subtitle: Text(
            [
              _existing!.code,
              _existing!.phone,
              _existing!.email,
            ].whereType<String>().join(' · '),
          ),
          trailing: TextButton(
            onPressed: () =>
                context.go(RouterNames.customerDetailsPath('${_existing!.id}')),
            child: const Text('Open'),
          ),
        ),
      if (_noMatch)
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'No customer with this contact yet. You can continue.',
            style: AppTextTheme.style(size: 13, color: AppColorData.textHint),
          ),
        ),
    ],
  );

  Widget _communicationTile(CustomerFollowUp f, CustomerLookups l) {
    final type =
        f.communicationTypeName ??
        l.communicationTypes
            .where((t) => t.id == f.communicationType)
            .map((t) => t.name)
            .firstOrNull;
    return ListTile(
      dense: true,
      title: Text(
        [
          if (f.communicationDate != null) AppFormat.date(f.communicationDate!),
          if (type != null) type,
        ].join(' · '),
      ),
      subtitle: Text(
        [
          if ((f.communicationNotes ?? '').isNotEmpty) f.communicationNotes!,
          if (f.nextFollowUpDate != null)
            'Next ${AppFormat.date(f.nextFollowUpDate!)}',
        ].join('\n'),
      ),
      trailing: f.id == null
          ? IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => setState(() => _draft!.followUps.remove(f)),
            )
          : null,
    );
  }
}
