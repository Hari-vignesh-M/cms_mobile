import 'package:flutter/material.dart';
import 'package:cms/common_widgets/widgets/common_avatar.dart';
import 'package:cms/common_widgets/widgets/common_card.dart';
import 'package:cms/common_widgets/widgets/common_state_widgets.dart';
import 'package:cms/common_widgets/widgets/common_status_badge.dart';
import 'package:cms/data/models/meta_lead/lead_demo_model.dart';
import 'package:cms/data/models/meta_lead/lead_follow_up_model.dart';
import 'package:cms/data/models/meta_lead/meta_lead_model.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

class _ViewAll extends StatelessWidget {
  const _ViewAll({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 10),
    ),
    child: const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('View all'),
        SizedBox(width: 4),
        Icon(Icons.arrow_forward_rounded, size: 16),
      ],
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.name,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
  });

  final String name;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          children: [
            InitialsAvatar(name: name, size: 38),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.style(
                      size: 18,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.style(
                      size: 13.5,
                      color: AppColorData.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Never wider than the title column, so long dates or large
            // text can't push the row off-screen.
            Flexible(child: trailing),
          ],
        ),
      ),
    );
  }
}

class UpcomingDemosCard extends StatelessWidget {
  const UpcomingDemosCard({
    super.key,
    required this.demos,
    required this.onOpenLead,
    required this.onViewAll,
  });

  final List<LeadDemo> demos;
  final void Function(String leadId) onOpenLead;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Upcoming Demo Schedules',
      accent: const Color(0xFFF59E0B),
      icon: Icons.event_available_rounded,
      trailing: _ViewAll(onTap: onViewAll),
      child: demos.isEmpty
          ? const EmptyState(
              title: 'No upcoming demos',
              message: 'Scheduled demos will appear here.',
              icon: Icons.event_busy_rounded,
            )
          : Column(
              children: [
                for (var i = 0; i < demos.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  _Row(
                    name: demos[i].leadName,
                    title: demos[i].leadName,
                    subtitle:
                        '${demos[i].leadLocation} · ${demos[i].assignedTo}',
                    onTap: () => onOpenLead(demos[i].leadId),
                    trailing: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          AppFormat.friendlyDate(demos[i].scheduledAt),
                          style: AppTextTheme.style(
                            size: 12,
                            weight: FontWeight.w700,
                            color: AppColorData.primary,
                          ),
                        ),
                        Text(
                          AppFormat.time(demos[i].scheduledAt),
                          style: AppTextTheme.style(
                            size: 11,
                            color: AppColorData.textHint,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class PendingFollowUpsCard extends StatelessWidget {
  const PendingFollowUpsCard({
    super.key,
    required this.followUps,
    required this.onOpenLead,
    required this.onViewAll,
  });

  final List<LeadFollowUp> followUps;
  final void Function(String leadId) onOpenLead;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Pending Follow-ups',
      accent: const Color(0xFFEC4899),
      icon: Icons.notifications_active_rounded,
      trailing: _ViewAll(onTap: onViewAll),
      child: followUps.isEmpty
          ? const EmptyState(
              title: 'All caught up',
              message: 'There are no pending follow-ups.',
              icon: Icons.task_alt_rounded,
            )
          : Column(
              children: [
                for (var i = 0; i < followUps.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  _Row(
                    name: followUps[i].leadName,
                    title: followUps[i].leadName,
                    subtitle: followUps[i].remarks,
                    onTap: () => onOpenLead(followUps[i].leadId),
                    trailing: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (followUps[i].isOverdue())
                          const StatusBadge(
                            label: 'Overdue',
                            color: AppColorData.danger,
                            dense: true,
                            filled: true,
                          ),
                        const SizedBox(height: 3),
                        Text(
                          AppFormat.friendlyDate(
                            followUps[i].nextFollowUpDate!,
                          ),
                          style: AppTextTheme.style(
                            size: 11.5,
                            weight: FontWeight.w700,
                            color: followUps[i].isOverdue()
                                ? AppColorData.danger
                                : AppColorData.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class RecentLeadsCard extends StatelessWidget {
  const RecentLeadsCard({
    super.key,
    required this.leads,
    required this.onOpenLead,
    required this.onViewAll,
  });

  final List<MetaLead> leads;
  final void Function(String leadId) onOpenLead;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Recently Added Leads',
      accent: const Color(0xFF0EA5E9),
      icon: Icons.person_add_alt_1_rounded,
      trailing: _ViewAll(onTap: onViewAll),
      child: leads.isEmpty
          ? const EmptyState(
              title: 'No leads yet',
              icon: Icons.people_outline_rounded,
            )
          : Column(
              children: [
                for (var i = 0; i < leads.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  _Row(
                    name: leads[i].name,
                    title: leads[i].name,
                    subtitle:
                        '${leads[i].location} · ${leads[i].campaignName} · ${AppFormat.dateTime(leads[i].createdAt)}',
                    onTap: () => onOpenLead(leads[i].id),
                    trailing: LeadStatusBadge(
                      leads[i].status,
                      dense: true,
                      showIcon: false,
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
