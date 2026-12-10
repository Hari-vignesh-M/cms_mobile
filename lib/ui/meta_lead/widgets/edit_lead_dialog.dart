import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/widgets/common_dialog_shell.dart';
import 'package:cms/common_widgets/widgets/common_dropdown.dart';
import 'package:cms/common_widgets/widgets/common_text_form_field.dart';
import 'package:cms/data/models/meta_lead/meta_lead_model.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';

/// Edits the contact + business fields of a lead. Returns the updated lead,
/// or null when cancelled.
Future<MetaLead?> showEditLeadDialog(BuildContext context, MetaLead lead) =>
    showDialog<MetaLead>(
      context: context,
      builder: (_) => _EditLeadDialog(lead: lead),
    );

class _EditLeadDialog extends StatefulWidget {
  const _EditLeadDialog({required this.lead});
  final MetaLead lead;

  @override
  State<_EditLeadDialog> createState() => _EditLeadDialogState();
}

class _EditLeadDialogState extends State<_EditLeadDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: widget.lead.name,
  );
  late final TextEditingController _email = TextEditingController(
    text: widget.lead.email,
  );
  late final TextEditingController _phone = TextEditingController(
    text: widget.lead.phone,
  );
  late final TextEditingController _location = TextEditingController(
    text: widget.lead.location,
  );
  late final TextEditingController _rooms = TextEditingController(
    text: '${widget.lead.rooms}',
  );
  late final TextEditingController _properties = TextEditingController(
    text: '${widget.lead.properties}',
  );
  late bool _needDemo = widget.lead.needDemo;

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _location, _rooms, _properties]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final updated = widget.lead.copyWith(
      name: _name.text.trim(),
      email: _email.text.trim(),
      phone: _phone.text.trim(),
      location: _location.text.trim(),
      rooms: int.parse(_rooms.text.trim()),
      properties: int.parse(_properties.text.trim()),
      needDemo: _needDemo,
    );
    Navigator.of(context).pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    return DialogShell(
      title: 'Edit Lead',
      subtitle: 'Update contact and business details',
      icon: Icons.edit_rounded,
      maxWidth: 600,
      actions: [
        AppOutlineButton(
          label: 'Cancel',
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton(
          label: 'Save Changes',
          icon: Icons.save_rounded,
          onPressed: _save,
        ),
      ],
      child: Form(
        key: _formKey,
        child: LayoutBuilder(
          builder: (context, c) {
            final twoCol = c.maxWidth > 440;
            Widget pair(Widget a, Widget b) => twoCol
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: a),
                      const SizedBox(width: 14),
                      Expanded(child: b),
                    ],
                  )
                : Column(children: [a, gap, b]);
            Widget side(Widget a, Widget b) => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: a),
                const SizedBox(width: 12),
                Expanded(child: b),
              ],
            );
            return Column(
              children: [
                AppTextField(
                  label: 'Contact person name',
                  controller: _name,
                  required: true,
                  prefixIcon: Icons.person_outline_rounded,
                  validator: (v) => Validators.required(v, 'Name'),
                ),
                gap,
                pair(
                  AppTextField(
                    label: 'Email address',
                    controller: _email,
                    required: true,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.mail_outline_rounded,
                    validator: Validators.email,
                  ),
                  AppTextField(
                    label: 'Contact number',
                    controller: _phone,
                    required: true,
                    keyboardType: TextInputType.phone,
                    prefixIcon: Icons.phone_outlined,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[0-9+\-\s()]'),
                      ),
                    ],
                    validator: Validators.phone,
                  ),
                ),
                gap,
                AppTextField(
                  label: 'Location',
                  controller: _location,
                  required: true,
                  prefixIcon: Icons.location_on_outlined,
                  validator: (v) => Validators.required(v, 'Location'),
                ),
                gap,
                side(
                  AppTextField(
                    label: 'No. of rooms',
                    controller: _rooms,
                    required: true,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    prefixIcon: Icons.bed_outlined,
                    validator: (v) => Validators.positiveInt(v, 'No. of rooms'),
                  ),
                  AppTextField(
                    label: 'No. of properties',
                    controller: _properties,
                    required: true,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    prefixIcon: Icons.apartment_rounded,
                    validator: (v) =>
                        Validators.positiveInt(v, 'No. of properties'),
                  ),
                ),
                gap,
                AppDropdown<bool>(
                  label: 'Need to schedule demo',
                  value: _needDemo,
                  items: const [
                    DropdownMenuItem(value: true, child: Text('Yes')),
                    DropdownMenuItem(value: false, child: Text('No')),
                  ],
                  onChanged: (v) => setState(() => _needDemo = v ?? false),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
