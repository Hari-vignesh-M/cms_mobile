import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/widgets/form_kit.dart';
import 'package:cms/data/models/crm_follow_up/crm_follow_up_model.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/viewModel/crm_follow_up_view_model/crm_follow_up_viewmodel.dart';

Future<ReminderRequest?> showReminderSheet(
  BuildContext context, {
  required List<UpcomingFollowUp> items,
}) =>
    showAppSheet<ReminderRequest>(context, (_) => _ReminderSheet(items: items));

/// Who gets the reminder and over which channel. Nothing is sent until the
/// caller receives the returned request and the user has confirmed there.
class _ReminderSheet extends StatefulWidget {
  const _ReminderSheet({required this.items});
  final List<UpcomingFollowUp> items;

  @override
  State<_ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<_ReminderSheet> {
  late bool _toSales = widget.items.any((e) => e.salesPersonId != null);
  var _extra = ExtraRecipient.none;
  int? _userId;
  bool _whatsApp = true;
  bool _email = false;
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _mail = TextEditingController();
  final _note = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    context.read<CrmFollowUpViewModel>().ensureRecipients();
    for (final c in [_name, _phone, _mail, _note]) {
      c.addListener(_schedulePreview);
    }
    _schedulePreview();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    for (final c in [_name, _phone, _mail, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  Timer? _debounce;
  int _seq = 0;
  bool _loadingPreview = false;
  String? _previewError;
  ReminderPreview _preview = const ReminderPreview();
  int _shown = 0;

  void _upd(VoidCallback f) {
    setState(f);
    _schedulePreview();
  }

  /// The web only previews when WhatsApp is on and someone will receive it.
  bool get _canPreview =>
      _whatsApp &&
      (_toSales ||
          (_extra == ExtraRecipient.user && _userId != null) ||
          (_extra == ExtraRecipient.other &&
              (_phone.text.trim().isNotEmpty || _mail.text.trim().isNotEmpty)));

  void _schedulePreview() {
    _debounce?.cancel();
    final id = ++_seq;
    if (!_canPreview) {
      if (mounted) {
        setState(() {
          _loadingPreview = false;
          _previewError = null;
          _preview = const ReminderPreview();
        });
      }
      return;
    }
    if (mounted) setState(() => _loadingPreview = true);
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      try {
        final p = await context.read<CrmFollowUpViewModel>().preview(_request);
        if (!mounted || id != _seq) return;
        setState(() {
          _preview = p;
          _previewError = null;
          _shown = 0;
        });
      } catch (_) {
        if (!mounted || id != _seq) return;
        setState(() {
          _preview = const ReminderPreview();
          _previewError = 'Could not build the preview';
        });
      } finally {
        if (mounted && id == _seq) setState(() => _loadingPreview = false);
      }
    });
  }

  ReminderRequest get _request => ReminderRequest(
    items: widget.items,
    sendToSalesPerson: _toSales,
    extra: _extra,
    extraUserId: _userId,
    extraName: _name.text,
    extraPhone: _phone.text,
    extraEmail: _mail.text,
    sendWhatsApp: _whatsApp,
    sendEmail: _email,
    note: _note.text,
  );

  void _submit() {
    final r = _request;
    final problem = r.error;
    if (problem != null) {
      _upd(() => _error = problem);
      return;
    }
    Navigator.pop(context, r);
  }

  @override
  Widget build(BuildContext context) {
    final users = context.watch<CrmFollowUpViewModel>().recipients;
    final n = widget.items.length;
    return AppSheetFrame(
      title: 'Send reminder',
      subtitle: n == 1 ? widget.items.first.name : '$n follow-ups selected',
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _error!,
                style: AppTextTheme.style(
                  size: 12.5,
                  color: AppColorData.danger,
                ),
              ),
            ),
          AppButton(
            label: 'Review and send',
            icon: Icons.send_rounded,
            expand: true,
            onPressed: _submit,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FormGroup(
              title: 'Send to',
              children: [
                FormSwitchRow(
                  label: 'The sales person',
                  value: _toSales,
                  onChanged: (v) => _upd(() => _toSales = v),
                ),
                FormSelectRow<ExtraRecipient>(
                  label: 'Also send to',
                  value: _extra,
                  options: const [
                    (ExtraRecipient.none, 'Nobody else'),
                    (ExtraRecipient.user, 'A team member'),
                    (ExtraRecipient.other, 'Someone else'),
                  ],
                  onChanged: (v) =>
                      _upd(() => _extra = v ?? ExtraRecipient.none),
                ),
                if (_extra == ExtraRecipient.user)
                  FormSelectRow<int>(
                    label: 'Team member',
                    value: users.any((u) => u.userId == _userId)
                        ? _userId
                        : null,
                    options: [for (final u in users) (u.userId, u.label)],
                    onChanged: (v) => _upd(() => _userId = v),
                  ),
                if (_extra == ExtraRecipient.other) ...[
                  FormTextRow(label: 'Name', controller: _name),
                  FormTextRow(
                    label: 'Phone',
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                  ),
                  FormTextRow(
                    label: 'Email',
                    controller: _mail,
                    keyboardType: TextInputType.emailAddress,
                  ),
                ],
              ],
            ),
            FormGroup(
              title: 'Send by',
              children: [
                FormSwitchRow(
                  label: 'WhatsApp',
                  value: _whatsApp,
                  onChanged: (v) => _upd(() => _whatsApp = v),
                ),
                FormSwitchRow(
                  label: 'Email',
                  value: _email,
                  onChanged: (v) => _upd(() => _email = v),
                ),
              ],
            ),
            FormGroup(
              title: 'Message',
              children: [
                FormTextRow(
                  label: 'Note (optional)',
                  controller: _note,
                  maxLines: 3,
                ),
              ],
            ),
            _previewGroup(),
          ],
        ),
      ),
    );
  }

  /// Read-only preview of the WhatsApp text, like the web's side panel.
  Widget _previewGroup() {
    String? hint;
    if (!_whatsApp) {
      hint = 'WhatsApp is off: only email goes out.';
    } else if (!_canPreview) {
      hint = _extra == ExtraRecipient.none && !_toSales
          ? 'Choose who gets the reminder to see the message.'
          : 'Add an extra person to see the message they get.';
    }
    final m = _preview.messages.isEmpty
        ? null
        : _preview.messages[_shown < _preview.messages.length ? _shown : 0];
    final Widget body;
    if (hint != null) {
      body = _previewNote(hint);
    } else if (_previewError != null) {
      body = _previewNote(_previewError!);
    } else if (m != null) {
      body = Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_preview.messages.length > 1)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < _preview.messages.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(right: 6, bottom: 10),
                        child: ChoiceChip(
                          label: Text(
                            '${_preview.messages[i].recipientName ?? _preview.messages[i].phone ?? 'Recipient'} '
                            '(${_preview.messages[i].followUpCount})',
                          ),
                          selected: i == _shown,
                          onSelected: (_) => setState(() => _shown = i),
                        ),
                      ),
                  ],
                ),
              ),
            Text(
              'To ${m.recipientLabel} · ${m.phone ?? 'no phone number, will not be sent'}',
              style: AppTextTheme.style(
                size: 12,
                color: m.phone == null
                    ? AppColorData.danger
                    : AppColorData.textHint,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFDCF8C6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text.rich(
                _whatsAppSpans(m.text),
                style: AppTextTheme.style(size: 13.5),
              ),
            ),
            for (final w in _preview.warnings)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  w,
                  style: AppTextTheme.style(
                    size: 12,
                    color: AppColorData.warning,
                  ),
                ),
              ),
          ],
        ),
      );
    } else if (_loadingPreview) {
      body = const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
      );
    } else {
      body = _previewNote('No WhatsApp message to send.');
    }
    return FormGroup(
      title: _loadingPreview && m != null
          ? 'WhatsApp preview · updating…'
          : 'WhatsApp preview',
      children: [body],
    );
  }

  Widget _previewNote(String text) => Padding(
    padding: const EdgeInsets.all(16),
    child: Text(
      text,
      style: AppTextTheme.style(size: 13, color: AppColorData.textHint),
    ),
  );
}

/// `*bold*` and `_italic_` as WhatsApp shows them.
TextSpan _whatsAppSpans(String text) {
  final parts = text.split(RegExp(r'(\*[^*\n]+\*|_[^_\n]+_)'));
  final marks = RegExp(r'(\*[^*\n]+\*|_[^_\n]+_)').allMatches(text).toList();
  final spans = <InlineSpan>[];
  for (var i = 0; i < parts.length; i++) {
    spans.add(TextSpan(text: parts[i]));
    if (i < marks.length) {
      final m = marks[i].group(0)!;
      spans.add(
        TextSpan(
          text: m.substring(1, m.length - 1),
          style: m.startsWith('*')
              ? const TextStyle(fontWeight: FontWeight.w800)
              : const TextStyle(fontStyle: FontStyle.italic),
        ),
      );
    }
  }
  return TextSpan(children: spans);
}
