import 'package:flutter/material.dart';
import 'package:cms/data/models/meta_lead/lead_status.dart';
import 'package:cms/data/models/meta_lead/meta_lead_model.dart';
import 'package:cms/utils/components/color/lead_status_colors.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// Popup with every status except the current one ("quick status update").
class LeadStatusMenu extends StatelessWidget {
  const LeadStatusMenu({
    super.key,
    required this.lead,
    required this.onSelected,
    this.child,
  });

  final MetaLead lead;
  final ValueChanged<LeadStatus> onSelected;

  /// Custom trigger; defaults to a swap icon button.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<LeadStatus>(
      tooltip: 'Quick status update',
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: onSelected,
      icon: child == null
          ? const Icon(Icons.swap_horiz_rounded, size: 20)
          : null,
      itemBuilder: (_) => [
        for (final s in LeadStatus.values)
          if (s != lead.status)
            PopupMenuItem<LeadStatus>(
              value: s,
              child: Row(
                children: [
                  Icon(s.icon, size: 18, color: s.color),
                  const SizedBox(width: 10),
                  Text(
                    s.label,
                    style: AppTextTheme.style(
                      size: 12.5,
                      weight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
      ],
      child: child,
    );
  }
}
