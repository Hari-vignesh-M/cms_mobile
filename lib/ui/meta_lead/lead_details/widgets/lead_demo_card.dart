import 'package:flutter/material.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/widgets/common_card.dart';
import 'package:cms/common_widgets/widgets/common_state_widgets.dart';
import 'package:cms/common_widgets/widgets/common_status_badge.dart';
import 'package:cms/data/models/meta_lead/lead_demo_model.dart';
import 'package:cms/data/models/meta_lead/lead_status.dart';
import 'package:cms/ui/meta_lead/lead_details/widgets/detail_primitives.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

Color demoStatusColor(LeadDemo d) {
  if (d.isMissed) return AppColorData.danger;
  switch (d.status) {
    case DemoStatus.scheduled:
      return const Color(0xFF7C3AED);
    case DemoStatus.completed:
      return AppColorData.success;
    case DemoStatus.cancelled:
      return AppColorData.textHint;
  }
}

String demoStatusLabel(LeadDemo d) =>
    d.isMissed ? 'Update needed' : d.status.label;

/// Demo details shown inside the lead profile.
class LeadDemoCard extends StatelessWidget {
  const LeadDemoCard({
    super.key,
    required this.demos,
    required this.onSchedule,
    required this.onReschedule,
    required this.onUpdateStatus,
  });

  final List<LeadDemo> demos;
  final VoidCallback onSchedule;
  final void Function(LeadDemo demo) onReschedule;
  final void Function(LeadDemo demo) onUpdateStatus;

  bool get _hasActive => demos.any((d) => d.status == DemoStatus.scheduled);

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Demo Details',
      icon: Icons.slideshow_rounded,
      trailing: _hasActive
          ? null
          : AppOutlineButton(
              label: 'Schedule',
              icon: Icons.add_rounded,
              onPressed: onSchedule,
            ),
      child: demos.isEmpty
          ? EmptyState(
              icon: Icons.event_busy_rounded,
              title: 'No demo scheduled',
              message: 'Schedule a demo to walk this lead through the product.',
              action: AppButton(
                label: 'Schedule Demo',
                icon: Icons.event_available_rounded,
                onPressed: onSchedule,
              ),
            )
          : Column(
              children: [
                for (var i = 0; i < demos.length; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  _DemoItem(
                    demo: demos[i],
                    onReschedule: () => onReschedule(demos[i]),
                    onUpdateStatus: () => onUpdateStatus(demos[i]),
                  ),
                ],
              ],
            ),
    );
  }
}

class _DemoItem extends StatelessWidget {
  const _DemoItem({
    required this.demo,
    required this.onReschedule,
    required this.onUpdateStatus,
  });

  final LeadDemo demo;
  final VoidCallback onReschedule;
  final VoidCallback onUpdateStatus;

  @override
  Widget build(BuildContext context) {
    final color = demoStatusColor(demo);
    final open = demo.status == DemoStatus.scheduled;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.event_rounded, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppFormat.date(demo.scheduledAt),
                      style: AppTextTheme.style(
                        size: 14,
                        weight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      AppFormat.time(demo.scheduledAt),
                      style: AppTextTheme.style(
                        size: 12,
                        color: AppColorData.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(
                label: demoStatusLabel(demo),
                color: color,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              MetaCaption('Conducted by ${demo.assignedTo}'),
              if (demo.rescheduleCount > 0)
                MetaCaption('Rescheduled ${demo.rescheduleCount}×'),
            ],
          ),
          if (demo.remarks.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              demo.remarks,
              style: AppTextTheme.style(
                size: 12,
                color: AppColorData.textSecondary,
                height: 1.4,
              ),
            ),
          ],
          if (open) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 38),
                  ),
                  onPressed: onReschedule,
                  icon: const Icon(Icons.update_rounded, size: 17),
                  label: const Text('Reschedule'),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 38),
                  ),
                  onPressed: onUpdateStatus,
                  icon: const Icon(Icons.fact_check_rounded, size: 17),
                  label: const Text('Update status'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
