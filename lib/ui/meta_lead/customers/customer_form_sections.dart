import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/widgets/form_kit.dart';
import 'package:cms/data/models/crm_customer/crm_customer_model.dart';
import 'package:cms/data/models/crm_lead/crm_lead_model.dart';
import 'package:cms/utils/components/color/app_color.dart';

Widget _remove(VoidCallback onTap) => TextButton(
  onPressed: onTap,
  style: TextButton.styleFrom(
    foregroundColor: AppColorData.danger,
    visualDensity: VisualDensity.compact,
    padding: const EdgeInsets.symmetric(horizontal: 8),
  ),
  child: const Text('Remove'),
);

/// Edits one [DraftAddress] in place.
class AddressEditor extends StatefulWidget {
  const AddressEditor({
    super.key,
    required this.address,
    required this.index,
    this.onRemove,
  });

  final DraftAddress address;
  final int index;
  final VoidCallback? onRemove;

  @override
  State<AddressEditor> createState() => _AddressEditorState();
}

class _AddressEditorState extends State<AddressEditor> {
  late final _country = TextEditingController(text: widget.address.country);
  late final _state = TextEditingController(text: widget.address.state);
  late final _city = TextEditingController(text: widget.address.city);
  late final _a1 = TextEditingController(text: widget.address.address1);
  late final _a2 = TextEditingController(text: widget.address.address2);

  @override
  void dispose() {
    for (final c in [_country, _state, _city, _a1, _a2]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.address;
    return FormGroup(
      title: 'Address ${widget.index + 1}',
      trailing: widget.onRemove == null ? null : _remove(widget.onRemove!),
      children: [
        FormSelectRow<String>(
          label: 'Address type',
          value: addressTypes.contains(a.type.trim()) ? a.type.trim() : null,
          noneLabel: 'Not set',
          options: [for (final t in addressTypes) (t, t)],
          onChanged: (v) => setState(() => a.type = v ?? ''),
        ),
        FormTextRow(
          label: 'Country',
          controller: _country,
          textCapitalization: TextCapitalization.words,
          onChanged: (v) => a.country = v,
        ),
        FormTextRow(
          label: 'State',
          controller: _state,
          textCapitalization: TextCapitalization.words,
          onChanged: (v) => a.state = v,
        ),
        FormTextRow(
          label: 'City',
          controller: _city,
          textCapitalization: TextCapitalization.words,
          onChanged: (v) => a.city = v,
        ),
        FormTextRow(
          label: 'Address line 1',
          controller: _a1,
          onChanged: (v) => a.address1 = v,
        ),
        FormTextRow(
          label: 'Address line 2',
          controller: _a2,
          onChanged: (v) => a.address2 = v,
        ),
      ],
    );
  }
}

/// Edits one [DraftDocument]; a new file is picked from the device.
class DocumentEditor extends StatefulWidget {
  const DocumentEditor({
    super.key,
    required this.doc,
    required this.index,
    required this.products,
    required this.onRemove,
  });

  final DraftDocument doc;
  final int index;
  final List<Lookup> products;
  final VoidCallback onRemove;

  @override
  State<DocumentEditor> createState() => _DocumentEditorState();
}

class _DocumentEditorState extends State<DocumentEditor> {
  late final _name = TextEditingController(text: widget.doc.fileName);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final r = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const [
        'pdf',
        'png',
        'jpg',
        'jpeg',
        'doc',
        'docx',
        'xls',
        'xlsx',
      ],
    );
    final file = r.firstOrNull;
    if (file?.path == null) return;
    setState(() {
      widget.doc.localPath = file!.path;
      if (_name.text.trim().isEmpty) {
        _name.text = file.name;
        widget.doc.fileName = file.name;
      }
    });
  }

  String get _fileLabel {
    final d = widget.doc;
    if ((d.localPath ?? '').isNotEmpty) {
      return d.localPath!.split(RegExp(r'[\\/]')).last;
    }
    if ((d.filePath ?? '').isNotEmpty) {
      return d.filePath!.split(RegExp(r'[\\/]')).last;
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.doc;
    final now = DateTime.now();
    return FormGroup(
      title: 'Document ${widget.index + 1}',
      trailing: _remove(widget.onRemove),
      children: [
        FormSelectRow<int>(
          label: 'Product',
          value: widget.products.any((p) => p.id == d.productId)
              ? d.productId
              : null,
          noneLabel: 'Not set',
          options: [for (final p in widget.products) (p.id, p.name)],
          onChanged: (v) => setState(() => d.productId = v),
        ),
        FormSelectRow<String>(
          label: 'Document type',
          value: customerDocumentTypes.contains(d.type) ? d.type : null,
          noneLabel: 'Not set',
          options: [for (final t in customerDocumentTypes) (t, t)],
          onChanged: (v) => setState(() => d.type = v ?? ''),
        ),
        FormDateRow(
          label: 'Expiry date',
          value: d.expiryDate,
          firstDate: DateTime(now.year - 5),
          lastDate: DateTime(now.year + 20, 12, 31),
          onChanged: (v) => setState(() => d.expiryDate = v),
        ),
        FormTextRow(
          label: 'File name',
          controller: _name,
          onChanged: (v) => d.fileName = v,
        ),
        FormPickRow(
          label: 'File',
          value: _fileLabel.isEmpty ? 'Choose a file' : _fileLabel,

          onTap: _pick,
        ),
      ],
    );
  }
}

/// Edits one [CustomerProduct] row (the web's Product Details tab).
class CustomerProductEditor extends StatefulWidget {
  const CustomerProductEditor({
    super.key,
    required this.product,
    required this.index,
    required this.lookups,
    required this.onChanged,
    required this.onRemove,
  });

  final CustomerProduct product;
  final int index;
  final CustomerLookups lookups;
  final ValueChanged<CustomerProduct> onChanged;
  final VoidCallback onRemove;

  @override
  State<CustomerProductEditor> createState() => _CustomerProductEditorState();
}

class _CustomerProductEditorState extends State<CustomerProductEditor> {
  late final _version = TextEditingController(text: widget.product.version);
  late final _device = TextEditingController(text: widget.product.deviceId);

  @override
  void dispose() {
    _version.dispose();
    _device.dispose();
    super.dispose();
  }

  CustomerProduct get _p => widget.product;

  @override
  Widget build(BuildContext context) {
    final l = widget.lookups;
    final now = DateTime.now();
    final first = DateTime(now.year - 10);
    final last = DateTime(now.year + 10, 12, 31);
    return FormGroup(
      title: 'Product ${widget.index + 1}',
      trailing: _remove(widget.onRemove),
      children: [
        FormSelectRow<int>(
          label: 'Product',
          required: true,
          value: l.products.any((x) => x.id == _p.productId)
              ? _p.productId
              : null,
          options: [for (final x in l.products) (x.id, x.name)],
          onChanged: (v) {
            final x = l.products.where((e) => e.id == v).firstOrNull;
            if (x != null) {
              widget.onChanged(
                _p.copyWith(productId: x.id, productName: x.name),
              );
            }
          },
        ),
        FormSelectRow<int>(
          label: 'Life cycle stage',
          value: l.stages.any((s) => s.id == _p.stageId) ? _p.stageId : null,
          noneLabel: 'Not set',
          options: [for (final s in l.stages) (s.id, s.name)],
          onChanged: (v) => widget.onChanged(
            _p.copyWith(stageId: v, stageName: l.stageName(v)),
          ),
        ),
        FormSelectRow<String>(
          label: 'Status',
          value: const ['Active', 'Inactive'].contains(_p.status)
              ? _p.status
              : null,
          noneLabel: 'Not set',
          options: const [('Active', 'Active'), ('Inactive', 'Inactive')],
          onChanged: (v) => widget.onChanged(_p.copyWith(status: v ?? '')),
        ),
        FormDateRow(
          label: 'Start date',
          value: _p.startDate,
          firstDate: first,
          lastDate: last,
          onChanged: (v) => widget.onChanged(_p.copyWith(startDate: v)),
        ),
        FormDateRow(
          label: 'End date',
          value: _p.endDate,
          firstDate: first,
          lastDate: last,
          onChanged: (v) => widget.onChanged(_p.copyWith(endDate: v)),
        ),
        FormSelectRow<String>(
          label: 'Billing cycle',
          value: billingCycles.contains(_p.billingCycle?.trim())
              ? _p.billingCycle!.trim()
              : null,
          noneLabel: 'Not set',
          options: [for (final b in billingCycles) (b, b)],
          onChanged: (v) =>
              widget.onChanged(_p.copyWith(billingCycle: v ?? '')),
        ),
        FormTextRow(
          label: 'Product version',
          controller: _version,
          onChanged: (v) => widget.onChanged(_p.copyWith(version: v)),
        ),
        FormTextRow(
          label: 'Device',
          controller: _device,
          onChanged: (v) => widget.onChanged(_p.copyWith(deviceId: v)),
        ),
      ],
    );
  }
}

/// Add a communication (+ optional next follow-up) to a customer.
Future<CustomerFollowUp?> showCustomerCommunicationSheet(
  BuildContext context, {
  required CustomerLookups lookups,
}) => showAppSheet<CustomerFollowUp>(
  context,
  (_) => _CommunicationSheet(lookups: lookups),
);

class _CommunicationSheet extends StatefulWidget {
  const _CommunicationSheet({required this.lookups});
  final CustomerLookups lookups;

  @override
  State<_CommunicationSheet> createState() => _CommunicationSheetState();
}

class _CommunicationSheetState extends State<_CommunicationSheet> {
  DateTime _date = DateTime.now();
  int? _type;
  int? _stage;
  int? _subStage;
  int? _salesPerson;
  bool _needed = false;
  DateTime? _next;
  String _status = 'Pending';
  bool _submitted = false;
  final _notes = TextEditingController();
  final _comments = TextEditingController();

  @override
  void dispose() {
    _notes.dispose();
    _comments.dispose();
    super.dispose();
  }

  void _save() {
    if (_type == null || (_needed && _next == null)) {
      setState(() => _submitted = true);
      return;
    }
    Navigator.pop(
      context,
      CustomerFollowUp(
        communicationDate: _date,
        communicationType: _type,
        communicationNotes: _notes.text.trim(),
        stageId: _stage,
        subStage: _subStage,
        stageStartDate: _stage == null ? null : _date,
        nextFollowUpDate: _needed ? _next : null,
        followUpStatus: _needed ? _status : '',
        followUpNotes: _comments.text.trim(),
        salesPersonId: _salesPerson,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lookups;
    final today = DateTime.now();
    return AppSheetFrame(
      title: 'Add communication',
      footer: AppButton(label: 'Add', expand: true, onPressed: _save),
      child: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FormGroup(
              title: 'Communication',
              children: [
                FormDateRow(
                  label: 'Date',
                  value: _date,
                  clearable: false,
                  firstDate: DateTime(today.year - 3),
                  lastDate: DateTime(today.year + 3, 12, 31),
                  onChanged: (v) => setState(() => _date = v ?? _date),
                ),
                FormSelectRow<int>(
                  label: 'Type',
                  required: true,
                  value: _type,
                  errorText: _submitted && _type == null
                      ? 'Choose the communication type'
                      : null,
                  options: [
                    for (final t in l.communicationTypes) (t.id, t.name),
                  ],
                  onChanged: (v) => setState(() => _type = v),
                ),
                FormSelectRow<int>(
                  label: 'Customer stage',
                  value: _stage,
                  noneLabel: 'Not set',
                  options: [for (final s in l.stages) (s.id, s.name)],
                  onChanged: (v) => setState(() => _stage = v),
                ),
                FormSelectRow<int>(
                  label: 'Sub stage',
                  value: _subStage,
                  noneLabel: 'Not set',
                  options: [for (final s in l.subStages) (s.id, s.name)],
                  onChanged: (v) => setState(() => _subStage = v),
                ),
                FormTextRow(label: 'Comments', controller: _notes, maxLines: 3),
                FormSelectRow<int>(
                  label: 'Sales person',
                  value: _salesPerson,
                  noneLabel: 'Not set',
                  options: [for (final p in l.salesPeople) (p.id, p.label)],
                  onChanged: (v) => setState(() => _salesPerson = v),
                ),
              ],
            ),
            FormGroup(
              title: 'Follow-up',
              children: [
                FormSwitchRow(
                  label: 'Follow-up needed',
                  value: _needed,
                  onChanged: (v) => setState(() => _needed = v),
                ),
                if (_needed) ...[
                  FormDateRow(
                    label: 'Next follow-up date',
                    required: true,
                    value: _next,
                    errorText: _submitted && _next == null
                        ? 'Pick the follow-up date'
                        : null,
                    firstDate: DateTime(today.year, today.month, today.day),
                    lastDate: DateTime(today.year + 3, 12, 31),
                    onChanged: (v) => setState(() => _next = v),
                  ),
                  FormSelectRow<String>(
                    label: 'Status',
                    value: _status,
                    options: [
                      for (final (v, label) in followUpStatuses) (v, label),
                    ],
                    onChanged: (v) => setState(() => _status = v ?? 'Pending'),
                  ),
                  FormTextRow(label: 'Follow-up notes', controller: _comments),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
