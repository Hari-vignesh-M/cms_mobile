import 'package:flutter/material.dart';
import 'package:cms/common_widgets/widgets/common_dropdown.dart';
import 'package:cms/data/models/meta_lead/lead_filter_model.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/utils/constants/app_constant.dart';

class LeadsPagination extends StatelessWidget {
  const LeadsPagination({
    super.key,
    required this.page,
    required this.pageSize,
    required this.onPage,
    required this.onPageSize,
  });

  final LeadPage page;
  final int pageSize;
  final ValueChanged<int> onPage;
  final ValueChanged<int> onPageSize;

  List<int?> _pages() {
    final total = page.totalPages;
    final cur = page.page;
    if (total <= 7) return [for (var i = 1; i <= total; i++) i];
    final set = <int>{1, total, cur, cur - 1, cur + 1}
      ..removeWhere((p) => p < 1 || p > total);
    final sorted = set.toList()..sort();
    final out = <int?>[];
    for (var i = 0; i < sorted.length; i++) {
      if (i > 0 && sorted[i] - sorted[i - 1] > 1) out.add(null);
      out.add(sorted[i]);
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final summary = Text(
      page.total == 0
          ? 'No leads'
          : 'Showing ${page.fromIndex}–${page.toIndex} of ${page.total} leads',
      style: AppTextTheme.style(size: 12, color: AppColorData.textSecondary),
    );

    final size = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Rows',
          style: AppTextTheme.style(
            size: 12,
            color: AppColorData.textSecondary,
          ),
        ),
        const SizedBox(width: 8),
        FilterDropdown<int>(
          hint: 'Rows',
          width: 76,
          value: pageSize,
          items: [
            for (final s in AppConstant.pageSizes)
              DropdownMenuItem<int?>(value: s, child: Text('$s')),
          ],
          onChanged: (v) => onPageSize(v ?? pageSize),
        ),
      ],
    );

    Widget nav() => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _PageBtn(
          icon: Icons.chevron_left_rounded,
          enabled: page.page > 1,
          onTap: () => onPage(page.page - 1),
        ),
        for (final p in _pages())
          if (p == null)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Text('…'),
            )
          else
            _PageBtn(
              label: '$p',
              selected: p == page.page,
              onTap: () => onPage(p),
            ),
        _PageBtn(
          icon: Icons.chevron_right_rounded,
          enabled: page.page < page.totalPages,
          onTap: () => onPage(page.page + 1),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 700) {
          return Column(
            children: [
              // Wraps to two lines on narrow phones / large text.
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [summary, size],
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: nav(),
              ),
            ],
          );
        }
        return Row(
          children: [
            summary,
            const SizedBox(width: 20),
            size,
            const Spacer(),
            nav(),
          ],
        );
      },
    );
  }
}

class _PageBtn extends StatelessWidget {
  const _PageBtn({
    this.label,
    this.icon,
    this.selected = false,
    this.enabled = true,
    required this.onTap,
  });

  final String? label;
  final IconData? icon;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: enabled && !selected ? onTap : null,
        child: Container(
          constraints: const BoxConstraints(minWidth: 36),
          height: 36,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            gradient: selected ? AppGradients.primary : null,
            color: selected ? null : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? AppColorData.primary : AppColorData.border,
            ),
          ),
          child: icon != null
              ? Icon(
                  icon,
                  size: 20,
                  color: enabled
                      ? AppColorData.textPrimary
                      : AppColorData.border,
                )
              : Text(
                  label!,
                  style: AppTextTheme.style(
                    size: 12.5,
                    weight: FontWeight.w700,
                    color: selected ? Colors.white : AppColorData.textPrimary,
                  ),
                ),
        ),
      ),
    );
  }
}
