import 'package:flutter/material.dart';
import 'package:cms/common_widgets/widgets/common_card.dart';
import 'package:cms/common_widgets/widgets/common_status_badge.dart';
import 'package:cms/data/models/crm_follow_up/crm_follow_up_model.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// "3 days overdue" / "Today" / "Tomorrow" / "In 5 days".
({String text, Color color}) dueLabel(int daysToGo) {
  if (daysToGo < 0) {
    final d = -daysToGo;
    return (
      text: d == 1 ? '1 day overdue' : '$d days overdue',
      color: AppColorData.danger,
    );
  }
  if (daysToGo == 0) return (text: 'Today', color: AppColorData.warning);
  if (daysToGo == 1) return (text: 'Tomorrow', color: AppColorData.info);
  return (text: 'In $daysToGo days', color: AppColorData.success);
}

class FollowUpCard extends StatelessWidget {
  const FollowUpCard({
    super.key,
    required this.item,
    required this.selected,
    required this.onTap,
    required this.onToggle,
    required this.onMenu,
    this.onCall,
  });

  final UpcomingFollowUp item;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onToggle;
  final VoidCallback onMenu;
  final VoidCallback? onCall;

  @override
  Widget build(BuildContext context) {
    final f = item;
    final due = dueLabel(f.daysToGo);
    final notes = f.followUpNotes ?? f.communicationNotes;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(4, 10, 4, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: selected,
            onChanged: (_) => onToggle(),
            visualDensity: VisualDensity.compact,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          f.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextTheme.style(
                            size: 15,
                            weight: FontWeight.w800,
                            color: AppColorData.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      StatusBadge(
                        label: f.isLead ? 'Lead' : 'Customer',
                        color: f.isLead
                            ? AppColorData.warning
                            : AppColorData.success,
                        dense: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      if (f.code != null) f.code!,
                      if (f.contactPerson != null) f.contactPerson!,
                      if (f.city != null) f.city!,
                      if (f.stage != null) f.stage!,
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.style(
                      size: 12,
                      color: AppColorData.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.event_rounded, size: 14, color: due.color),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          [
                            if (f.nextFollowUpDate != null)
                              AppFormat.date(f.nextFollowUpDate!),
                            due.text,
                            if (f.followUpStatus != null) f.followUpStatus!,
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextTheme.style(
                            size: 12,
                            weight: FontWeight.w700,
                            color: due.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (notes != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      notes,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.style(
                        size: 12,
                        color: AppColorData.textHint,
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.person_outline_rounded,
                        size: 13,
                        color: AppColorData.textHint,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          [
                            if ((f.salesPersonName ?? '').isNotEmpty)
                              f.salesPersonName!,
                            f.reminderCount == 0
                                ? 'Not reminded'
                                : 'Reminded ${f.reminderCount}×',
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextTheme.style(
                            size: 11.5,
                            color: AppColorData.textHint,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Column(
            children: [
              if (onCall != null)
                IconButton(
                  tooltip: 'Call ${f.name}',
                  visualDensity: VisualDensity.compact,
                  onPressed: onCall,
                  icon: const Icon(
                    Icons.call_rounded,
                    color: AppColorData.callButton,
                  ),
                ),
              IconButton(
                tooltip: 'Actions',
                visualDensity: VisualDensity.compact,
                onPressed: onMenu,
                icon: const Icon(Icons.more_vert_rounded, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
