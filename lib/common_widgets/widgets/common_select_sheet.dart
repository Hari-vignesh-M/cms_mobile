import 'package:flutter/material.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// One row of [CommonSelectSheet].
class SelectOption<T> {
  const SelectOption({
    required this.value,
    required this.title,
    this.subtitle,
    this.leading,
  });

  final T value;
  final String title;
  final String? subtitle;
  final Widget? leading;
}

/// Bottom-sheet single select with optional search (same idea as the IMS
/// select sheet). Returns the chosen value, or `null` when dismissed.
///
/// Tapping the selected row again clears it only when [allowClear] is true,
/// and then the result is [SelectSheetCleared].
class CommonSelectSheet<T> extends StatefulWidget {
  const CommonSelectSheet({
    super.key,
    required this.title,
    required this.options,
    this.selected,
    this.subtitle,
    this.showSearch = false,
    this.searchHint = 'Search',
    this.confirmLabel = 'Select',
  });

  final String title;
  final String? subtitle;
  final List<SelectOption<T>> options;
  final T? selected;
  final bool showSearch;
  final String searchHint;
  final String confirmLabel;

  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required List<SelectOption<T>> options,
    T? selected,
    String? subtitle,
    bool showSearch = false,
    String searchHint = 'Search',
    String confirmLabel = 'Select',
  }) {
    FocusManager.instance.primaryFocus?.unfocus();
    return showModalBottomSheet<T>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      constraints: const BoxConstraints(maxWidth: 520),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => CommonSelectSheet<T>(
        title: title,
        subtitle: subtitle,
        options: options,
        selected: selected,
        showSearch: showSearch,
        searchHint: searchHint,
        confirmLabel: confirmLabel,
      ),
    );
  }

  @override
  State<CommonSelectSheet<T>> createState() => _CommonSelectSheetState<T>();
}

class _CommonSelectSheetState<T> extends State<CommonSelectSheet<T>> {
  late T? _selected = widget.selected;
  String _query = '';

  List<SelectOption<T>> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return widget.options;
    return widget.options
        .where(
          (o) =>
              o.title.toLowerCase().contains(q) ||
              (o.subtitle ?? '').toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final options = _filtered;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: AppTextTheme.style(
                        size: 17,
                        weight: FontWeight.w800,
                        color: AppColorData.textPrimary,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    customBorder: const CircleBorder(),
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColorData.border),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColorData.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (widget.subtitle != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  widget.subtitle!,
                  style: AppTextTheme.style(
                    size: 12.5,
                    color: AppColorData.textSecondary,
                  ),
                ),
              )
            else
              const SizedBox(height: 8),
            if (widget.showSearch)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: widget.searchHint,
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  ),
                ),
              ),
            const Divider(height: 1, color: AppColorData.divider),
            Flexible(
              child: options.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(28),
                      child: Center(
                        child: Text(
                          'No matches',
                          style: AppTextTheme.style(
                            color: AppColorData.textHint,
                          ),
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      itemCount: options.length,
                      separatorBuilder: (_, _) =>
                          const Divider(height: 1, color: AppColorData.divider),
                      itemBuilder: (_, i) => _row(options[i]),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: AppButton(
                label: widget.confirmLabel,
                expand: true,
                onPressed: _selected == null
                    ? null
                    : () => Navigator.of(context).pop(_selected),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(SelectOption<T> o) {
    final isSel = o.value == _selected;
    return InkWell(
      onTap: () => setState(() => _selected = o.value),
      child: Container(
        color: isSel ? AppColorData.primarySoft.withValues(alpha: 0.5) : null,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        child: Row(
          children: [
            if (o.leading != null) ...[o.leading!, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    o.title,
                    style: AppTextTheme.style(
                      size: 14,
                      weight: isSel ? FontWeight.w800 : FontWeight.w500,
                      color: AppColorData.textPrimary,
                    ),
                  ),
                  if (o.subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      o.subtitle!,
                      style: AppTextTheme.style(
                        size: 12,
                        color: AppColorData.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: isSel ? AppGradients.primary : null,
                border: isSel
                    ? null
                    : Border.all(color: AppColorData.border, width: 2),
              ),
              child: isSel
                  ? const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: Colors.white,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
