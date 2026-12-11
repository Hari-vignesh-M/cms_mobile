import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/widgets/common_calendar_sheet.dart';
import 'package:cms/common_widgets/widgets/common_select_sheet.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// Building blocks for edit screens and filter sheets.
///
/// Forms: fields sit in a grouped card ([FormGroup]) separated by hairlines,
/// with a floating label and no per-field box. Pick-lists open the common
/// select sheet ([FormSelectRow]); dates open the common calendar sheet
/// ([FormDateRow]). Filters: [AppSheetFrame] with a Reset action and a
/// sticky "Show results" button, [FilterRow] / [FilterSegments] inside.

// ---------------------------------------------------------------- pickers

/// Wraps a pick so "nothing / Any" (a null value) can be told apart from a
/// dismissed sheet (which returns null).
class Picked<T> {
  const Picked(this.value);
  final T? value;

  @override
  bool operator ==(Object other) => other is Picked<T> && other.value == value;

  @override
  int get hashCode => Object.hash(T, value);
}

/// Opens the common select sheet. Returns null if dismissed, otherwise a
/// [Picked] holding the choice (its value is null for a "none" option).
Future<Picked<T>?> pickValue<T>(
  BuildContext context, {
  required String title,
  required List<(T?, String)> options,
  T? selected,
  bool search = false,
}) => CommonSelectSheet.show<Picked<T>>(
  context,
  title: title,
  showSearch: search || options.length > 8,
  selected: Picked<T>(selected),
  options: [
    for (final (v, label) in options)
      SelectOption<Picked<T>>(value: Picked<T>(v), title: label),
  ],
);

/// Multi-select version (products). Returns the chosen ids, or null if
/// dismissed.
Future<Set<int>?> pickMany(
  BuildContext context, {
  required String title,
  required List<(int, String)> options,
  required Set<int> selected,
}) => showModalBottomSheet<Set<int>>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.white,
  constraints: const BoxConstraints(maxWidth: 520),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  ),
  builder: (_) =>
      _ManySheet(title: title, options: options, selected: selected),
);

class _ManySheet extends StatefulWidget {
  const _ManySheet({
    required this.title,
    required this.options,
    required this.selected,
  });
  final String title;
  final List<(int, String)> options;
  final Set<int> selected;

  @override
  State<_ManySheet> createState() => _ManySheetState();
}

class _ManySheetState extends State<_ManySheet> {
  late final Set<int> _sel = {...widget.selected};

  @override
  Widget build(BuildContext context) => AppSheetFrame(
    title: widget.title,
    onReset: _sel.isEmpty ? null : () => setState(_sel.clear),
    resetLabel: 'Clear',
    padBody: false,
    footer: AppButton(
      label: _sel.isEmpty ? 'Done' : 'Done (${_sel.length})',
      expand: true,
      onPressed: () => Navigator.pop(context, _sel),
    ),
    child: Column(
      children: [
        for (final (id, name) in widget.options)
          CheckboxListTile(
            value: _sel.contains(id),
            onChanged: (on) =>
                setState(() => on == true ? _sel.add(id) : _sel.remove(id)),
            title: Text(name, style: AppTextTheme.style(size: 14.5)),
            controlAffinity: ListTileControlAffinity.trailing,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            activeColor: AppColorData.primary,
          ),
      ],
    ),
  );
}

// ------------------------------------------------------------ sheet frame

Future<T?> showAppSheet<T>(BuildContext context, WidgetBuilder builder) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    constraints: const BoxConstraints(maxWidth: 560),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: builder,
  );
}

/// Sheet layout: grab handle, title + optional action, scrolling body, and a
/// sticky footer that stays above the keyboard.
class AppSheetFrame extends StatelessWidget {
  const AppSheetFrame({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.onReset,
    this.resetLabel = 'Reset',
    this.footer,
    this.padBody = true,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final VoidCallback? onReset;
  final String resetLabel;
  final Widget? footer;
  final bool padBody;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            margin: const EdgeInsets.only(top: 10),
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColorData.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 8, 6),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextTheme.style(
                        size: 18,
                        weight: FontWeight.w800,
                        color: AppColorData.textPrimary,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextTheme.style(
                          size: 12.5,
                          color: AppColorData.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              if (onReset != null)
                TextButton(onPressed: onReset, child: Text(resetLabel)),
              IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.maybePop(context),
                icon: const Icon(Icons.close_rounded, size: 22),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColorData.divider),
        Flexible(
          child: SingleChildScrollView(
            padding: padBody
                ? const EdgeInsets.fromLTRB(20, 8, 20, 12)
                : EdgeInsets.zero,
            child: child,
          ),
        ),
        if (footer != null)
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColorData.divider)),
              ),
              child: footer,
            ),
          ),
      ],
    ),
  );
}

// ---------------------------------------------------------------- filters

/// A filter line: label on the left, current choice on the right, chevron.
class FilterRow extends StatelessWidget {
  const FilterRow({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.active = false,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  /// Highlights the value when a filter is set.
  final bool active;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.style(
                size: 14.5,
                weight: FontWeight.w600,
                color: AppColorData.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 3,
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: AppTextTheme.style(
                size: 14,
                weight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? AppColorData.primary : AppColorData.textHint,
              ),
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: AppColorData.textHint,
          ),
        ],
      ),
    ),
  );
}

/// Pick-one filter row that opens the common select sheet. The first option
/// should be the "Any" entry (null value).
class FilterPick<T> extends StatelessWidget {
  const FilterPick({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final List<(T?, String)> options;
  final T? value;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final current = options.where((o) => o.$1 == value).firstOrNull;
    return FilterRow(
      label: label,
      value: current?.$2 ?? options.first.$2,
      active: value != null,
      onTap: () async {
        final r = await pickValue<T>(
          context,
          title: label,
          options: options,
          selected: value,
        );
        if (r != null) onChanged(r.value);
      },
    );
  }
}

/// Date-range filter row (common calendar sheet).
class FilterDates extends StatelessWidget {
  const FilterDates({
    super.key,
    required this.label,
    required this.from,
    required this.to,
    required this.onChanged,
    this.yearsBack = 3,
    this.yearsAhead = 1,
  });

  final String label;
  final DateTime? from;
  final DateTime? to;
  final void Function(DateTime? from, DateTime? to) onChanged;
  final int yearsBack;
  final int yearsAhead;

  @override
  Widget build(BuildContext context) {
    final text = from == null
        ? 'Any date'
        : to == null || AppFormat.sameDay(from!, to!)
        ? AppFormat.date(from!)
        : '${AppFormat.date(from!)} – ${AppFormat.date(to!)}';
    return FilterRow(
      label: label,
      value: text,
      active: from != null,
      onTap: () async {
        final now = DateTime.now();
        final r = await CommonCalendarSheet.pickRange(
          context,
          firstDate: DateTime(now.year - yearsBack),
          lastDate: DateTime(now.year + yearsAhead, 12, 31),
          initial: from == null
              ? null
              : DateTimeRange(start: from!, end: to ?? from!),
        );
        if (r != null) onChanged(r.start, r.end);
      },
    );
  }
}

/// Two or three mutually exclusive options as a segmented control.
class FilterSegments<T> extends StatelessWidget {
  const FilterSegments({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColorData.pageBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (final (v, label) in options)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(v),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: v == value ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: v == value
                        ? [
                            BoxShadow(
                              color: AppColorData.shadow,
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.style(
                      size: 13,
                      weight: v == value ? FontWeight.w800 : FontWeight.w500,
                      color: v == value
                          ? AppColorData.primary
                          : AppColorData.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Thin divider between filter rows.
class FilterDivider extends StatelessWidget {
  const FilterDivider({super.key});
  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, color: AppColorData.divider);
}

// ------------------------------------------------------------------ forms

/// A titled section of a form: bold heading, then a white card holding the
/// fields stacked with even spacing (label above each box).
class FormGroup extends StatelessWidget {
  const FormGroup({
    super.key,
    this.title,
    required this.children,
    this.note,
    this.trailing,
  });

  /// Small action at the right of the title (e.g. "Remove").
  final Widget? trailing;
  final String? title;
  final List<Widget> children;
  final String? note;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 0, 8),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 16,
                  decoration: BoxDecoration(
                    gradient: AppGradients.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title!,
                    style: AppTextTheme.style(
                      size: 15.5,
                      weight: FontWeight.w800,
                      color: AppColorData.textPrimary,
                    ),
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
          ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColorData.divider),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(height: 16),
                children[i],
              ],
            ],
          ),
        ),
        if (note != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
            child: Text(
              note!,
              style: AppTextTheme.style(size: 12, color: AppColorData.textHint),
            ),
          ),
      ],
    ),
  );
}

/// Label with a red asterisk, for mandatory fields.
TextSpan _requiredSpan(String label) => TextSpan(
  text: label,
  children: const [
    TextSpan(
      text: ' *',
      style: TextStyle(color: AppColorData.danger, fontWeight: FontWeight.w800),
    ),
  ],
);

/// The bold label shown above every field.
class FormFieldLabel extends StatelessWidget {
  const FormFieldLabel(this.label, {super.key, this.required = false});

  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 2, bottom: 7),
    child: Text.rich(
      required ? _requiredSpan(label) : TextSpan(text: label),
      style: AppTextTheme.style(
        size: 13.5,
        weight: FontWeight.w700,
        color: AppColorData.textPrimary,
      ),
    ),
  );
}

const _fieldRadius = 12.0;
const _fieldFill = Color(0xFFF8FAFC);
const _fieldBorder = Color(0xFFD7E0E8);

OutlineInputBorder _outline(Color c, [double w = 1.2]) => OutlineInputBorder(
  borderRadius: BorderRadius.circular(_fieldRadius),
  borderSide: BorderSide(color: c, width: w),
);

String _enterHint(String label) => 'Enter ${label.toLowerCase()}';
String _selectHint(String label) => 'Select ${label.toLowerCase()}';

/// Outlined text field with its label above and a hint inside.
class FormTextRow extends StatelessWidget {
  const FormTextRow({
    super.key,
    required this.label,
    required this.controller,
    this.required = false,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
    this.maxLength,
    this.maxLines = 1,
    this.textCapitalization = TextCapitalization.none,
    this.onChanged,
    this.hint,
    this.prefixIcon,
  });

  final String label;
  final TextEditingController controller;
  final bool required;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final int? maxLength;
  final int maxLines;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onChanged;

  /// Placeholder inside the box; defaults to "Enter <label>".
  final String? hint;
  final IconData? prefixIcon;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      FormFieldLabel(label, required: required),
      TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        validator: validator,
        onChanged: onChanged,
        maxLength: maxLength,
        minLines: maxLines > 1 ? 3 : 1,
        maxLines: maxLines,
        textCapitalization: textCapitalization,
        // Single-line fields move to the next one; notes keep the Enter key.
        textInputAction: maxLines > 1
            ? TextInputAction.newline
            : TextInputAction.next,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        cursorColor: AppColorData.primary,
        style: AppTextTheme.style(
          size: 15,
          weight: FontWeight.w500,
          color: AppColorData.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: hint ?? _enterHint(label),
          hintStyle: AppTextTheme.style(
            size: 14.5,
            color: AppColorData.textHint,
          ),
          prefixIcon: prefixIcon == null
              ? null
              : Icon(prefixIcon, size: 20, color: AppColorData.textHint),
          filled: true,
          fillColor: _fieldFill,
          isDense: true,
          counterText: '',
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
          border: _outline(_fieldBorder),
          enabledBorder: _outline(_fieldBorder),
          focusedBorder: _outline(AppColorData.primary, 1.8),
          errorBorder: _outline(AppColorData.danger),
          focusedErrorBorder: _outline(AppColorData.danger, 1.8),
          errorStyle: AppTextTheme.style(size: 12, color: AppColorData.danger),
          errorMaxLines: 2,
        ),
      ),
    ],
  );
}

/// Outlined box that shows the chosen value (or a hint) and opens a picker.
class FormPickRow extends StatelessWidget {
  const FormPickRow({
    super.key,
    required this.label,
    required this.onTap,
    this.value,
    this.required = false,
    this.errorText,
    this.trailing,
    this.hint,
  });

  final String label;
  final String? value;
  final VoidCallback onTap;
  final bool required;
  final String? errorText;
  final Widget? trailing;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FormFieldLabel(label, required: required),
        Material(
          color: _fieldFill,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_fieldRadius),
            side: BorderSide(
              color: hasError ? AppColorData.danger : _fieldBorder,
              width: 1.2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              FocusScope.of(context).unfocus();
              onTap();
            },
            splashColor: AppColorData.primary.withValues(alpha: 0.08),
            highlightColor: AppColorData.primary.withValues(alpha: 0.04),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        value ?? hint ?? _selectHint(label),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: value == null
                            ? AppTextTheme.style(
                                size: 14.5,
                                color: AppColorData.textHint,
                              )
                            : AppTextTheme.style(
                                size: 15,
                                weight: FontWeight.w500,
                                color: AppColorData.textPrimary,
                              ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    trailing ??
                        const Padding(
                          padding: EdgeInsets.only(right: 6),
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 22,
                            color: AppColorData.textSecondary,
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
            child: Text(
              errorText!,
              style: AppTextTheme.style(size: 12, color: AppColorData.danger),
            ),
          ),
      ],
    );
  }
}

/// Up to three options as tappable radio choices (like "Male / Female").
class FormChoiceRow<T> extends StatelessWidget {
  const FormChoiceRow({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.required = false,
    this.errorText,
    this.allowClear = false,
  });

  final String label;
  final List<(T, String)> options;
  final T? value;
  final ValueChanged<T?> onChanged;
  final bool required;
  final String? errorText;

  /// Tapping the chosen option again clears it.
  final bool allowClear;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      FormFieldLabel(label, required: required),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (v, text) in options)
            _Choice(
              text: text,
              selected: v == value,
              onTap: () {
                FocusScope.of(context).unfocus();
                onChanged(v == value && allowClear ? null : v);
              },
            ),
        ],
      ),
      if (errorText != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
          child: Text(
            errorText!,
            style: AppTextTheme.style(size: 12, color: AppColorData.danger),
          ),
        ),
    ],
  );
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Material(
      color: selected ? AppColorData.primarySoft : _fieldFill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_fieldRadius),
        side: BorderSide(
          color: selected ? AppColorData.primary : _fieldBorder,
          width: selected ? 1.6 : 1.2,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(_fieldRadius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(
                    color: selected
                        ? AppColorData.primary
                        : AppColorData.border,
                    width: selected ? 5.5 : 2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  text,
                  style: AppTextTheme.style(
                    size: 14,
                    weight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? AppColorData.primary
                        : AppColorData.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Pick-one row for forms (common select sheet).
class FormSelectRow<T> extends StatelessWidget {
  const FormSelectRow({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.required = false,
    this.errorText,
    this.noneLabel,
  });

  final String label;
  final List<(T, String)> options;
  final T? value;
  final ValueChanged<T?> onChanged;
  final bool required;
  final String? errorText;

  /// When set, the sheet offers this entry to clear the value.
  final String? noneLabel;

  @override
  Widget build(BuildContext context) {
    // A short list reads better as radio choices than behind a sheet.
    if (options.isNotEmpty && options.length <= 3) {
      return FormChoiceRow<T>(
        label: label,
        options: options,
        value: value,
        onChanged: onChanged,
        required: required,
        errorText: errorText,
        allowClear: noneLabel != null,
      );
    }
    final shown = options.where((o) => o.$1 == value).firstOrNull?.$2;
    return FormPickRow(
      label: label,
      value: shown,
      required: required,
      errorText: errorText,
      onTap: () async {
        final r = await pickValue<T>(
          context,
          title: label,
          selected: value,
          options: [
            if (noneLabel != null) (null, noneLabel!),
            for (final (v, l) in options) (v, l),
          ],
        );
        if (r != null) onChanged(r.value);
      },
    );
  }
}

/// Date row for forms (common calendar sheet). Shows a clear button when set.
class FormDateRow extends StatelessWidget {
  const FormDateRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.required = false,
    this.errorText,
    this.firstDate,
    this.lastDate,
    this.clearable = true,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final bool required;
  final String? errorText;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final bool clearable;

  @override
  Widget build(BuildContext context) => FormPickRow(
    label: label,
    value: value == null ? null : AppFormat.date(value!),
    hint: 'Pick a date',
    required: required,
    errorText: errorText,
    trailing: clearable && value != null
        ? IconButton(
            tooltip: 'Clear',
            onPressed: () => onChanged(null),
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.close_rounded, size: 18),
          )
        : const Padding(
            padding: EdgeInsets.only(right: 8),
            child: Icon(
              Icons.calendar_today_outlined,
              size: 18,
              color: AppColorData.textHint,
            ),
          ),
    onTap: () async {
      final d = await CommonCalendarSheet.pickDate(
        context,
        title: label,
        initial: value ?? DateTime.now(),
        firstDate: firstDate,
        lastDate: lastDate,
      );
      if (d != null) onChanged(d);
    },
  );
}

/// Multi-select row (products): shows the chosen names, opens a checklist.
class FormManyRow extends StatelessWidget {
  const FormManyRow({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final String label;
  final List<(int, String)> options;
  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context) {
    final names = [
      for (final (id, n) in options)
        if (selected.contains(id)) n,
    ];
    return FormPickRow(
      label: label,
      value: names.isEmpty ? null : names.join(', '),
      onTap: () async {
        final r = await pickMany(
          context,
          title: label,
          options: options,
          selected: selected,
        );
        if (r != null) onChanged(r);
      },
    );
  }
}

class FormSwitchRow extends StatelessWidget {
  const FormSwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => onChanged(!value),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextTheme.style(
                size: 14.5,
                weight: FontWeight.w600,
                color: AppColorData.textPrimary,
              ),
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    ),
  );
}

/// Sticky save bar for full-screen forms.
class FormFooter extends StatelessWidget {
  const FormFooter({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) =>
      // Hidden while the keyboard is open; the keyboard's Done key takes over.
      View.of(context).viewInsets.bottom > 0
      ? const SizedBox.shrink()
      : SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColorData.divider)),
            ),
            child: AppButton(
              label: label,
              loading: loading,
              expand: true,
              onPressed: loading ? null : onPressed,
            ),
          ),
        );
}

/// 46px rounded icon button used beside the search field (filter, add, export).
class SquareIconButton extends StatelessWidget {
  const SquareIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: filled ? AppColorData.primary : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: filled ? AppColorData.primary : AppColorData.border,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          width: 46,
          height: 46,
          child: Icon(
            icon,
            color: filled ? Colors.white : AppColorData.primary,
          ),
        ),
      ),
    ),
  );
}

/// One entry of [showActionSheet].
class SheetAction<T> {
  const SheetAction(this.value, this.label, this.icon, {this.danger = false});

  final T value;
  final String label;
  final IconData icon;
  final bool danger;
}

/// A row's "..." menu as a bottom sheet of tappable actions.
Future<T?> showActionSheet<T>(
  BuildContext context, {
  required String title,
  String? subtitle,
  required List<SheetAction<T>> actions,
}) => showAppSheet<T>(
  context,
  (ctx) => AppSheetFrame(
    title: title,
    subtitle: subtitle,
    padBody: false,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        children: [
          for (final a in actions)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              leading: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: (a.danger ? AppColorData.danger : AppColorData.primary)
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  a.icon,
                  size: 20,
                  color: a.danger ? AppColorData.danger : AppColorData.primary,
                ),
              ),
              title: Text(
                a.label,
                style: AppTextTheme.style(
                  size: 14.5,
                  weight: FontWeight.w600,
                  color: a.danger
                      ? AppColorData.danger
                      : AppColorData.textPrimary,
                ),
              ),
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: AppColorData.textHint,
              ),
              onTap: () => Navigator.pop(ctx, a.value),
            ),
        ],
      ),
    ),
  ),
);
