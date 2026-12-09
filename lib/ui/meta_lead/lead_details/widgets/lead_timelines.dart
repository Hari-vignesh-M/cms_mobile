import 'package:flutter/material.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/widgets/common_card.dart';
import 'package:cms/common_widgets/widgets/common_state_widgets.dart';
import 'package:cms/common_widgets/widgets/common_status_badge.dart';
import 'package:cms/data/models/meta_lead/lead_follow_up_model.dart';
import 'package:cms/data/models/meta_lead/lead_status_history_model.dart';
import 'package:cms/ui/meta_lead/lead_details/widgets/detail_primitives.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/color/lead_status_colors.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// Pending highlight + full follow-up timeline for one lead.
class LeadFollowUpCard extends StatelessWidget {
  const LeadFollowUpCard({
    super.key,
    required this.followUps,
    required this.onAdd,
    required this.onComplete,
  });

  final List<LeadFollowUp> followUps;
  final VoidCallback onAdd;
  final void Function(LeadFollowUp followUp) onComplete;

  @override
  Widget build(BuildContext context) {
    final pending = followUps.where((f) => f.isPending).toList()
      ..sort((a, b) => a.nextFollowUpDate!.compareTo(b.nextFollowUpDate!));

    return SectionCard(
      title: 'Follow-ups',
      subtitle: pending.isEmpty ? null : '${pending.length} pending',
      icon: Icons.notifications_active_rounded,
      trailing: AppOutlineButton(
        label: 'Add',
        icon: Icons.add_rounded,
        onPressed: onAdd,
      ),
      child: followUps.isEmpty
          ? EmptyState(
              icon: Icons.forum_outlined,
              title: 'No follow-ups yet',
              message: 'Log a note and schedule the next touchpoint.',
              action: AppButton(
                label: 'Add Follow-up',
                icon: Icons.add_comment_rounded,
                onPressed: onAdd,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final f in pending) ...[
                  _PendingBanner(followUp: f, onComplete: () => onComplete(f)),
                  const SizedBox(height: 10),
                ],
                if (pending.isNotEmpty) const SizedBox(height: 8),
                Text(
                  'TIMELINE',
                  style: AppTextTheme.style(
                    size: 10.5,
                    weight: FontWeight.w700,
                    color: AppColorData.textHint,
                  ),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < followUps.length; i++)
                  TimelineTile(
                    isLast: i == followUps.length - 1,
                    color: followUps[i].isCompleted
                        ? AppColorData.success
                        : (followUps[i].isOverdue()
                              ? AppColorData.danger
                              : AppColorData.accent),
                    icon: followUps[i].isCompleted ? Icons.check_rounded : null,
                    child: _FollowUpEntry(f: followUps[i]),
                  ),
              ],
            ),
    );
  }
}

class _PendingBanner extends StatelessWidget {
  const _PendingBanner({required this.followUp, required this.onComplete});
  final LeadFollowUp followUp;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final overdue = followUp.isOverdue();
    final color = overdue ? AppColorData.danger : AppColorData.warning;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                overdue ? Icons.warning_amber_rounded : Icons.schedule_rounded,
                size: 18,
                color: color,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  overdue
                      ? 'Overdue since ${AppFormat.date(followUp.nextFollowUpDate!)}'
                      : 'Due ${AppFormat.friendlyDate(followUp.nextFollowUpDate!)}',
                  style: AppTextTheme.style(
                    size: 12.5,
                    weight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
              if (overdue)
                const StatusBadge(
                  label: 'Overdue',
                  color: AppColorData.danger,
                  dense: true,
                  filled: true,
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            followUp.remarks,
            style: AppTextTheme.style(
              size: 12,
              color: AppColorData.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          MetaCaption('Assigned to ${followUp.assignedTo}'),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 36),
              foregroundColor: AppColorData.success,
              side: BorderSide(
                color: AppColorData.success.withValues(alpha: 0.5),
              ),
            ),
            onPressed: onComplete,
            icon: const Icon(Icons.check_circle_outline_rounded, size: 17),
            label: const Text('Mark as done'),
          ),
        ],
      ),
    );
  }
}

class _FollowUpEntry extends StatelessWidget {
  const _FollowUpEntry({required this.f});
  final LeadFollowUp f;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          f.remarks,
          style: AppTextTheme.style(
            size: 12.5,
            weight: FontWeight.w600,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 4),
        MetaCaption('${f.createdBy} · ${AppFormat.dateTime(f.createdAt)}'),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            if (f.isCompleted)
              StatusBadge(
                label:
                    'Done ${f.completedAt == null ? '' : AppFormat.date(f.completedAt!)}'
                        .trim(),
                color: AppColorData.success,
                icon: Icons.check_circle_rounded,
                dense: true,
              )
            else if (f.nextFollowUpDate != null)
              StatusBadge(
                label: f.isOverdue()
                    ? 'Overdue · ${AppFormat.date(f.nextFollowUpDate!)}'
                    : 'Next: ${AppFormat.date(f.nextFollowUpDate!)}',
                color: f.isOverdue()
                    ? AppColorData.danger
                    : AppColorData.accent,
                icon: Icons.event_rounded,
                dense: true,
              ),
            StatusBadge(
              label: f.assignedTo,
              color: AppColorData.textSecondary,
              icon: Icons.person_rounded,
              dense: true,
            ),
          ],
        ),
        if (f.isCompleted && (f.completionRemarks ?? '').isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            'Outcome: ${f.completionRemarks}',
            style: AppTextTheme.style(
              size: 11.5,
              color: AppColorData.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

/// Audit trail of every status change.
class StatusHistoryCard extends StatelessWidget {
  const StatusHistoryCard({super.key, required this.history});
  final List<LeadStatusHistory> history;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Status History',
      subtitle: 'Every change with who made it and when',
      icon: Icons.history_rounded,
      child: history.isEmpty
          ? const EmptyState(
              title: 'No status changes yet',
              icon: Icons.history_toggle_off_rounded,
            )
          : Column(
              children: [
                for (var i = 0; i < history.length; i++)
                  TimelineTile(
                    isLast: i == history.length - 1,
                    color: history[i].toStatus.color,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (history[i].fromStatus != null) ...[
                              LeadStatusBadge(
                                history[i].fromStatus!,
                                dense: true,
                                showIcon: false,
                              ),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 14,
                                color: AppColorData.textHint,
                              ),
                            ],
                            LeadStatusBadge(
                              history[i].toStatus,
                              dense: true,
                              showIcon: false,
                            ),
                          ],
                        ),
                        if (history[i].remarks.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            history[i].remarks,
                            style: AppTextTheme.style(
                              size: 12,
                              color: AppColorData.textSecondary,
                              height: 1.4,
                            ),
                          ),
                        ],
                        const SizedBox(height: 4),
                        MetaCaption(
                          '${history[i].changedBy} · ${AppFormat.dateTime(history[i].changedAt)}',
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
