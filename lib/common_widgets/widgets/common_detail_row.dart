import 'package:flutter/material.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// Label on the left, value on the right – for info cards and detail
/// screens. [uppercaseLabel] gives the small tracked-caps label style.
class DetailRow extends StatelessWidget {
  const DetailRow({
    super.key,
    required this.label,
    required this.value,
    this.uppercaseLabel = true,
    this.valueColor,
    this.bottomPadding = 14,
  });

  final String label;
  final String value;
  final bool uppercaseLabel;
  final Color? valueColor;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              uppercaseLabel ? label.toUpperCase() : label,
              style: AppTextTheme.style(
                size: uppercaseLabel ? 11 : 13,
                weight: FontWeight.w600,
                color: uppercaseLabel
                    ? AppColorData.textHint
                    : AppColorData.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppTextTheme.style(
                size: 14,
                weight: FontWeight.w700,
                color: valueColor ?? AppColorData.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
