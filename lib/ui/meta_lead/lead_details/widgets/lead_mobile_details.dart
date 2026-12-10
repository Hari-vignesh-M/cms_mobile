import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cms/common_widgets/toast_widget/app_toast.dart';
import 'package:cms/common_widgets/widgets/common_avatar.dart';
import 'package:cms/data/models/meta_lead/lead_demo_model.dart';
import 'package:cms/data/models/meta_lead/lead_follow_up_model.dart';
import 'package:cms/data/models/meta_lead/lead_status.dart';
import 'package:cms/data/models/meta_lead/meta_lead_model.dart';
import 'package:cms/ui/meta_lead/lead_details/widgets/lead_demo_card.dart';
import 'package:cms/ui/meta_lead/lead_details/widgets/lead_timelines.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/color/lead_status_colors.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/viewModel/meta_lead_view_model/meta_lead_detail_viewmodel.dart';

/// Every action the mobile Lead Details screen can trigger. The screen wires
/// these to the view model (and dialogs); the widgets below only call them.
class LeadDetailCallbacks {
  const LeadDetailCallbacks({
    required this.onCall,
    required this.onWhatsApp,
    required this.onEmail,
    required this.onSms,
    required this.onMap,
    required this.onEdit,
    required this.onStatus,
    required this.onAddFollowUp,
    required this.onCompleteFollowUp,
    required this.onScheduleDemo,
    required this.onRescheduleDemo,
    required this.onDemoStatus,
  });

  final VoidCallback onCall;
  final VoidCallback onWhatsApp;
  final VoidCallback onEmail;
  final VoidCallback onSms;
  final VoidCallback onMap;
  final VoidCallback onEdit;
  final VoidCallback onStatus;
  final VoidCallback onAddFollowUp;
  final void Function(LeadFollowUp f) onCompleteFollowUp;
  final VoidCallback onScheduleDemo;
  final void Function(LeadDemo d) onRescheduleDemo;
  final void Function(LeadDemo d) onDemoStatus;
}

/// Phone layout of Lead Details: profile header with stage progress, round
/// contact buttons, key figures, an "Up next" card and Overview / Activity /
/// Demos tabs.
class LeadMobileDetails extends StatefulWidget {
  const LeadMobileDetails({
    super.key,
    required this.vm,
    required this.lead,
    required this.actions,
  });

  final MetaLeadDetailViewModel vm;
  final MetaLead lead;
  final LeadDetailCallbacks actions;

  @override
  State<LeadMobileDetails> createState() => _LeadMobileDetailsState();
}

class _LeadMobileDetailsState extends State<LeadMobileDetails> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final lead = widget.lead;
    final a = widget.actions;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ProfileHeader(
          lead: lead,
          step: vm.pipelineStep,
          isLost: vm.isLost,
          onStatus: a.onStatus,
          onEdit: a.onEdit,
          onMap: a.onMap,
        ),
        const SizedBox(height: 14),
        _ContactBar(actions: a),
        const SizedBox(height: 14),
        _KeyFigures(lead: lead),
        const SizedBox(height: 14),
        _UpNextCard(demo: vm.activeDemo, followUp: vm.nextFollowUp, actions: a),
        const SizedBox(height: 18),
        _SegmentedTabs(
          selected: _tab,
          onChanged: (i) => setState(() => _tab = i),
          labels: [
            'Overview',
            'Activity${vm.activityCount > 0 ? ' · ${vm.activityCount}' : ''}',
            'Demos${vm.demos.isNotEmpty ? ' · ${vm.demos.length}' : ''}',
          ],
        ),
        const SizedBox(height: 14),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOut,
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, 0.03),
                end: Offset.zero,
              ).animate(anim),
              child: child,
            ),
          ),
          child: KeyedSubtree(
            key: ValueKey(_tab),
            child: switch (_tab) {
              0 => _OverviewTab(lead: lead, actions: a),
              1 => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LeadFollowUpCard(
                    followUps: vm.followUps,
                    onAdd: a.onAddFollowUp,
                    onComplete: a.onCompleteFollowUp,
                  ),
                  const SizedBox(height: 14),
                  StatusHistoryCard(history: vm.history),
                ],
              ),
              _ => LeadDemoCard(
                demos: vm.demos,
                onSchedule: a.onScheduleDemo,
                onReschedule: a.onRescheduleDemo,
                onUpdateStatus: a.onDemoStatus,
              ),
            },
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- header --

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.lead,
    required this.step,
    required this.isLost,
    required this.onStatus,
    required this.onEdit,
    required this.onMap,
  });

  final MetaLead lead;
  final int step;
  final bool isLost;
  final VoidCallback onStatus;
  final VoidCallback onEdit;
  final VoidCallback onMap;

  @override
  Widget build(BuildContext context) {
    final tone = lead.status.color;
    return _Surface(
      gradient: LinearGradient(
        colors: [tone.withValues(alpha: 0.13), Colors.white],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const [0, 0.62],
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: tone, width: 2),
                ),
                child: InitialsAvatar(name: lead.name, size: 58),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lead.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.style(
                        size: 19,
                        weight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _CopyChip(text: lead.id, label: 'Lead ID'),
                        Text(
                          'Added ${AppFormat.timeAgo(lead.createdAt)}',
                          style: AppTextTheme.style(
                            size: 12,
                            color: AppColorData.textHint,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              _RoundIconButton(
                icon: Icons.edit_rounded,
                color: const Color(0xFFD97706),
                tooltip: 'Edit lead',
                onTap: onEdit,
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Location (opens maps) + tappable status.
          Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: onMap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 17,
                          color: Color(0xFFEC4899),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            lead.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextTheme.style(
                              size: 13,
                              weight: FontWeight.w600,
                              color: AppColorData.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: _StatusButton(status: lead.status, onTap: onStatus),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _StageProgress(step: step, isLost: isLost, tone: tone),
        ],
      ),
    );
  }
}

/// Status pill with a dropdown arrow: tap to change the status.
class _StatusButton extends StatelessWidget {
  const _StatusButton({required this.status, required this.onTap});
  final LeadStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = status.color;
    return Material(
      color: c.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 7, 6, 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(status.icon, size: 15, color: c),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  status.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.style(
                    size: 12.5,
                    weight: FontWeight.w800,
                    color: c,
                  ),
                ),
              ),
              Icon(Icons.expand_more_rounded, size: 18, color: c),
            ],
          ),
        ),
      ),
    );
  }
}

/// Six-segment pipeline bar; a single red bar when the lead is lost.
class _StageProgress extends StatelessWidget {
  const _StageProgress({
    required this.step,
    required this.isLost,
    required this.tone,
  });

  final int step;
  final bool isLost;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    final total = MetaLeadDetailViewModel.pipeline.length;
    final caption = isLost
        ? 'Lead marked as lost'
        : step >= total
        ? 'Converted · pipeline complete'
        : 'Stage $step of $total · next: '
              '${MetaLeadDetailViewModel.pipeline[step].label}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var i = 0; i < total; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 250 + i * 60),
                  height: 6,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: isLost
                        ? AppColorData.danger.withValues(alpha: 0.75)
                        : i < step
                        ? tone
                        : AppColorData.border,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 7),
        Text(
          caption,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.style(
            size: 11.5,
            weight: FontWeight.w600,
            color: isLost ? AppColorData.danger : AppColorData.textHint,
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------- contacts --

class _ContactBar extends StatelessWidget {
  const _ContactBar({required this.actions});
  final LeadDetailCallbacks actions;

  @override
  Widget build(BuildContext context) {
    return _Surface(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Row(
        children: [
          _ContactButton(
            label: 'Call',
            color: AppColorData.success,
            filled: true,
            icon: const Icon(Icons.call_rounded, color: Colors.white),
            onTap: actions.onCall,
          ),
          _ContactButton(
            label: 'WhatsApp',
            color: const Color(0xFF22C55E),
            icon: Image.asset('assets/images/ic_whatsapp.png', height: 24),
            onTap: actions.onWhatsApp,
          ),
          _ContactButton(
            label: 'Email',
            color: AppColorData.info,
            icon: Image.asset('assets/images/ic_mail.png', height: 24),
            onTap: actions.onEmail,
          ),
          _ContactButton(
            label: 'SMS',
            color: const Color(0xFF7C3AED),
            icon: const Icon(Icons.sms_rounded, color: Color(0xFF7C3AED)),
            onTap: actions.onSms,
          ),
        ],
      ),
    );
  }
}

class _ContactButton extends StatelessWidget {
  const _ContactButton({
    required this.label,
    required this.color,
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  final String label;
  final Color color;
  final Widget icon;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: filled ? AppGradients.fill(color) : null,
                    color: filled ? null : color.withValues(alpha: 0.12),
                    boxShadow: filled
                        ? [
                            BoxShadow(
                              color: color.withValues(alpha: 0.35),
                              blurRadius: 12,
                              offset: const Offset(0, 5),
                            ),
                          ]
                        : null,
                  ),
                  child: icon,
                ),
                const SizedBox(height: 7),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.style(
                    size: 12,
                    weight: FontWeight.w700,
                    color: AppColorData.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------- key figures --

class _KeyFigures extends StatelessWidget {
  const _KeyFigures({required this.lead});
  final MetaLead lead;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _Figure(
            icon: Icons.bed_rounded,
            color: AppColorData.info,
            value: '${lead.rooms}',
            label: lead.rooms == 1 ? 'Room' : 'Rooms',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _Figure(
            icon: Icons.apartment_rounded,
            color: const Color(0xFF7C3AED),
            value: '${lead.properties}',
            label: lead.properties == 1 ? 'Property' : 'Properties',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _Figure(
            icon: Icons.slideshow_rounded,
            color: lead.needDemo ? AppColorData.success : AppColorData.textHint,
            value: lead.needDemo ? 'Yes' : 'No',
            label: 'Demo needed',
          ),
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTextTheme.style(size: 20, weight: FontWeight.w800),
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.style(
              size: 11.5,
              weight: FontWeight.w600,
              color: AppColorData.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------- up next --

class _UpNextCard extends StatelessWidget {
  const _UpNextCard({
    required this.demo,
    required this.followUp,
    required this.actions,
  });

  final LeadDemo? demo;
  final LeadFollowUp? followUp;
  final LeadDetailCallbacks actions;

  @override
  Widget build(BuildContext context) {
    final d = demo;
    final f = followUp;

    late final Color color;
    late final IconData icon;
    late final String title;
    late final String detail;
    late final List<Widget> buttons;

    if (d != null) {
      color = const Color(0xFF7C3AED);
      icon = Icons.event_available_rounded;
      title =
          'Demo · ${AppFormat.friendlyDate(d.scheduledAt)}, '
          '${AppFormat.time(d.scheduledAt)}';
      detail =
          'With ${d.assignedTo}'
          '${d.remarks.isEmpty ? '' : ' · ${d.remarks}'}';
      buttons = [
        _PillButton(
          label: 'Reschedule',
          color: color,
          onTap: () => actions.onRescheduleDemo(d),
        ),
        _PillButton(
          label: 'Update',
          color: color,
          filled: true,
          onTap: () => actions.onDemoStatus(d),
        ),
      ];
    } else if (f != null) {
      final overdue = f.isOverdue();
      color = overdue ? AppColorData.danger : const Color(0xFFD97706);
      icon = overdue
          ? Icons.warning_amber_rounded
          : Icons.notifications_active_rounded;
      title = overdue
          ? 'Follow-up overdue · ${AppFormat.date(f.nextFollowUpDate!)}'
          : 'Follow-up · ${AppFormat.friendlyDate(f.nextFollowUpDate!)}';
      detail = f.remarks.isEmpty ? 'Assigned to ${f.assignedTo}' : f.remarks;
      buttons = [
        _PillButton(
          label: 'Mark done',
          color: color,
          filled: true,
          onTap: () => actions.onCompleteFollowUp(f),
        ),
      ];
    } else {
      color = AppColorData.primary;
      icon = Icons.flag_rounded;
      title = 'No next step planned';
      detail = 'Keep the lead warm: plan a follow-up or a demo.';
      buttons = [
        _PillButton(
          label: 'Follow-up',
          color: const Color(0xFFD97706),
          onTap: actions.onAddFollowUp,
        ),
        _PillButton(
          label: 'Demo',
          color: const Color(0xFF7C3AED),
          onTap: actions.onScheduleDemo,
        ),
      ];
    }

    return _Surface(
      border: color.withValues(alpha: 0.28),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: AppGradients.fill(color),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'UP NEXT',
                      style: AppTextTheme.style(
                        size: 10.5,
                        weight: FontWeight.w800,
                        color: color,
                      ).copyWith(letterSpacing: 1),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      style: AppTextTheme.style(
                        size: 14.5,
                        weight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      detail,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.style(
                        size: 12.5,
                        color: AppColorData.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: buttons,
          ),
        ],
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.color,
    required this.onTap,
    this.filled = false,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? color : color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Text(
            label,
            style: AppTextTheme.style(
              size: 12.5,
              weight: FontWeight.w800,
              color: filled ? Colors.white : color,
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ tabs --

/// iOS-style segmented control with a sliding indicator.
class _SegmentedTabs extends StatelessWidget {
  const _SegmentedTabs({
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColorData.primarySoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth / labels.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                left: w * selected,
                top: 0,
                bottom: 0,
                width: w,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColorData.shadow,
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < labels.length; i++)
                    Expanded(
                      child: Semantics(
                        selected: i == selected,
                        button: true,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            onChanged(i);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal: 4,
                            ),
                            child: Text(
                              labels[i],
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextTheme.style(
                                size: 13,
                                weight: i == selected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: i == selected
                                    ? AppColorData.primary
                                    : AppColorData.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.lead, required this.actions});
  final MetaLead lead;
  final LeadDetailCallbacks actions;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _InfoGroup(
          title: 'Contact',
          rows: [
            _InfoRow(
              icon: Icons.call_rounded,
              color: AppColorData.success,
              label: 'Phone',
              value: lead.phone,
              onTap: actions.onCall,
              copyable: true,
            ),
            _InfoRow(
              icon: Icons.mail_rounded,
              color: AppColorData.info,
              label: 'Email',
              value: lead.email,
              onTap: actions.onEmail,
              copyable: true,
            ),
            _InfoRow(
              icon: Icons.location_on_rounded,
              color: const Color(0xFFEC4899),
              label: 'Location',
              value: lead.location,
              onTap: actions.onMap,
            ),
          ],
        ),
        const SizedBox(height: 14),
        _InfoGroup(
          title: 'Lead source',
          rows: [
            _InfoRow(
              icon: Icons.public_rounded,
              color: AppColorData.info,
              label: 'Source',
              value: 'Meta · ${lead.source}',
            ),
            _InfoRow(
              icon: Icons.flag_rounded,
              color: const Color(0xFFEC4899),
              label: 'Campaign',
              value: lead.campaignName,
            ),
            _InfoRow(
              icon: Icons.groups_2_rounded,
              color: const Color(0xFF7C3AED),
              label: 'Ad set',
              value: lead.adSetName,
            ),
            _InfoRow(
              icon: Icons.ads_click_rounded,
              color: AppColorData.warning,
              label: 'Ad',
              value: lead.adName,
            ),
          ],
        ),
        const SizedBox(height: 14),
        _InfoGroup(
          title: 'Ownership',
          rows: [
            _InfoRow(
              icon: Icons.support_agent_rounded,
              color: AppColorData.success,
              label: 'Assigned to',
              value: lead.assignedTo ?? 'Unassigned',
              onTap: actions.onEdit,
              actionIcon: Icons.edit_outlined,
            ),
            _InfoRow(
              icon: Icons.event_rounded,
              color: AppColorData.primary,
              label: 'Created',
              value: AppFormat.dateTime(lead.createdAt),
            ),
          ],
        ),
      ],
    );
  }
}

class _InfoGroup extends StatelessWidget {
  const _InfoGroup({required this.title, required this.rows});
  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title.toUpperCase(),
            style: AppTextTheme.style(
              size: 11,
              weight: FontWeight.w800,
              color: AppColorData.textHint,
            ).copyWith(letterSpacing: 0.8),
          ),
        ),
        _Surface(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    indent: 62,
                    color: AppColorData.divider,
                  ),
                rows[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// List row: tap runs [onTap]; long-press (or the copy icon) copies the value.
class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    this.onTap,
    this.copyable = false,
    this.actionIcon,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final VoidCallback? onTap;
  final bool copyable;
  final IconData? actionIcon;

  void _copy(BuildContext context) {
    if (value.isEmpty) return;
    Clipboard.setData(ClipboardData(text: value));
    HapticFeedback.mediumImpact();
    AppToast.success(context, '$label copied');
  }

  @override
  Widget build(BuildContext context) {
    final shown = value.isEmpty ? '—' : value;
    return InkWell(
      onTap: onTap,
      onLongPress: copyable ? () => _copy(context) : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTextTheme.style(
                      size: 11.5,
                      weight: FontWeight.w600,
                      color: AppColorData.textHint,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    shown,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.style(
                      size: 14,
                      weight: FontWeight.w700,
                      color: onTap != null
                          ? AppColorData.textPrimary
                          : AppColorData.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            if (copyable)
              IconButton(
                tooltip: 'Copy $label',
                visualDensity: VisualDensity.compact,
                onPressed: () => _copy(context),
                icon: const Icon(
                  Icons.copy_rounded,
                  size: 18,
                  color: AppColorData.textHint,
                ),
              )
            else if (onTap != null)
              Padding(
                padding: const EdgeInsets.all(10),
                child: Icon(
                  actionIcon ?? Icons.chevron_right_rounded,
                  size: 20,
                  color: AppColorData.textHint,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- shared --

/// Tap-to-copy ID chip.
class _CopyChip extends StatelessWidget {
  const _CopyChip({required this.text, required this.label});
  final String text;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () {
          Clipboard.setData(ClipboardData(text: text));
          HapticFeedback.selectionClick();
          AppToast.success(context, '$label copied');
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColorData.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '#$text',
                style: AppTextTheme.style(
                  size: 11.5,
                  weight: FontWeight.w700,
                  color: AppColorData.textSecondary,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.copy_rounded,
                size: 12,
                color: AppColorData.textHint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: color.withValues(alpha: 0.12),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, size: 19, color: color),
          ),
        ),
      ),
    );
  }
}

/// White rounded card surface used by every block on this screen.
class _Surface extends StatelessWidget {
  const _Surface({
    required this.child,
    this.padding = EdgeInsets.zero,
    this.gradient,
    this.border,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Gradient? gradient;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: gradient == null ? Colors.white : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border ?? AppColorData.border),
        boxShadow: const [
          BoxShadow(
            color: AppColorData.shadow,
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          type: MaterialType.transparency,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Bottom sheet with every lead action, opened by the floating button.
Future<void> showLeadActionsSheet(
  BuildContext context, {
  required MetaLead lead,
  required LeadDetailCallbacks actions,
}) {
  Widget item(
    IconData icon,
    Color color,
    String title,
    String sub,
    VoidCallback fn,
  ) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
    leading: Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        gradient: AppGradients.fill(color),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(icon, color: Colors.white, size: 21),
    ),
    title: Text(
      title,
      style: AppTextTheme.style(size: 14.5, weight: FontWeight.w800),
    ),
    subtitle: Text(
      sub,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextTheme.style(size: 12, color: AppColorData.textSecondary),
    ),
    onTap: () {
      Navigator.of(context, rootNavigator: true).pop();
      fn();
    },
  );

  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                'Actions for ${lead.name}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.style(size: 16, weight: FontWeight.w800),
              ),
            ),
            item(
              Icons.swap_horiz_rounded,
              AppColorData.primary,
              'Update status',
              'Now: ${lead.status.label}',
              actions.onStatus,
            ),
            item(
              Icons.add_comment_rounded,
              const Color(0xFFD97706),
              'Add follow-up',
              'Log a note and set the next date',
              actions.onAddFollowUp,
            ),
            item(
              Icons.event_available_rounded,
              const Color(0xFF7C3AED),
              'Schedule demo',
              'Book a product demo',
              actions.onScheduleDemo,
            ),
            item(
              Icons.edit_rounded,
              const Color(0xFF0EA5E9),
              'Edit lead',
              'Contact details, requirements, owner',
              actions.onEdit,
            ),
          ],
        ),
      ),
    ),
  );
}
