import 'package:flutter/material.dart';
import 'package:cms/data/models/meta_lead/lead_status.dart';
import 'package:cms/utils/components/color/lead_status_colors.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// Rounded pill used for every status / tag in the module.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.dense = false,
    this.filled = false,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final bool dense;

  /// Solid background with white text (used for emphasis such as "Overdue").
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : color;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 10,
        vertical: dense ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: filled ? color : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: dense ? 11 : 13, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.style(
                size: dense ? 10.5 : 11.5,
                weight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LeadStatusBadge extends StatelessWidget {
  const LeadStatusBadge(
    this.status, {
    super.key,
    this.dense = false,
    this.showIcon = true,
  });

  final LeadStatus status;
  final bool dense;
  final bool showIcon;

  @override
  Widget build(BuildContext context) => StatusBadge(
    label: status.label,
    color: status.color,
    icon: showIcon ? status.icon : null,
    dense: dense,
  );
}
