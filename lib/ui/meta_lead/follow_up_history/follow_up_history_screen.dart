import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/toast_widget/app_toast.dart';
import 'package:cms/common_widgets/widgets/common_avatar.dart';
import 'package:cms/common_widgets/widgets/common_card.dart';
import 'package:cms/common_widgets/widgets/common_page_header.dart';
import 'package:cms/common_widgets/widgets/common_state_widgets.dart';
import 'package:cms/common_widgets/widgets/common_status_badge.dart';
import 'package:cms/data/models/meta_lead/lead_follow_up_model.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/ui/meta_lead/widgets/follow_up_dialog.dart';
import 'package:cms/ui/meta_lead/widgets/remarks_dialog.dart';
import 'package:cms/ui/meta_lead/widgets/tab_chips.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/utils/responsive/app_responsive.dart';
import 'package:cms/viewModel/base_view_model/base_view_model.dart';
import 'package:cms/viewModel/meta_lead_view_model/meta_lead_follow_up_viewmodel.dart';

class FollowUpHistoryScreen extends StatefulWidget {
  const FollowUpHistoryScreen({super.key});

  @override
  State<FollowUpHistoryScreen> createState() => _FollowUpHistoryScreenState();
}

class _FollowUpHistoryScreenState extends State<FollowUpHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MetaLeadFollowUpViewModel>().ensureLoaded();
    });
  }

  void _toast(ActionResult r) {
    if (mounted) AppToast.show(context, r.message, isError: !r.ok);
  }

  Future<void> _add() async {
    final vm = context.read<MetaLeadFollowUpViewModel>();
    final leads = await vm.leadOptions();
    if (!mounted) return;
    final input = await showFollowUpDialog(
      context,
      leadOptions: leads,
      teamMembers: vm.teamMembers,
    );
    if (input == null || !mounted) return;
    _toast(
      await vm.addFollowUp(
        leadId: input.leadId,
        remarks: input.remarks,
        nextDate: input.nextDate,
        assignedTo: input.assignedTo,
      ),
    );
  }

  Future<void> _complete(LeadFollowUp f) async {
    final vm = context.read<MetaLeadFollowUpViewModel>();
    final remarks = await showRemarksDialog(
      context,
      title: 'Mark follow-up as done',
      subtitle: f.leadName,
      label: 'Outcome',
      hint: 'What happened on this follow-up? (optional)',
      confirmLabel: 'Mark as done',
      icon: Icons.check_circle_outline_rounded,
    );
    if (remarks == null || !mounted) return;
    _toast(await vm.complete(f, remarks));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MetaLeadFollowUpViewModel>();
    final pad = AppResponsive.pagePadding(context);

    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: vm.reload,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              pad,
              pad,
              pad,
              pad + MediaQuery.paddingOf(context).bottom,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1500),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _header(vm),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        TabChips(
                          items: [
                            TabChipItem(
                              'Pending',
                              vm.countOf(FollowUpTab.pending),
                              color: const Color(0xFFD97706),
                            ),
                            TabChipItem(
                              'Overdue',
                              vm.countOf(FollowUpTab.overdue),
                              color: AppColorData.danger,
                            ),
                            TabChipItem(
                              'Completed',
                              vm.countOf(FollowUpTab.completed),
                              color: AppColorData.success,
                            ),
                            TabChipItem('All', vm.countOf(FollowUpTab.all)),
                          ],
                          selected: vm.tab.index,
                          onSelected: (i) => vm.setTab(FollowUpTab.values[i]),
                        ),
                        ListSearchField(
                          hint: 'Search lead, remarks or assignee',
                          onChanged: vm.setSearch,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _body(vm),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (vm.isActionBusy || (vm.isBusy && vm.followUps.isNotEmpty))
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(minHeight: 3),
          ),
      ],
    );
  }

  Widget _header(MetaLeadFollowUpViewModel vm) {
    if (AppResponsive.isMobile(context)) {
      return Row(
        children: [
          Expanded(
            child: Text(
              'Track every follow-up',
              style: AppTextTheme.style(
                size: 13,
                weight: FontWeight.w700,
                color: AppColorData.textSecondary,
              ),
            ),
          ),
          AppTonalButton(
            label: 'Add Follow-up',
            icon: Icons.add_comment_rounded,
            onPressed: vm.isBusy ? null : _add,
          ),
        ],
      );
    }
    return PageHeader(
      title: 'Follow-up History',
      subtitle: 'Track every follow-up across all leads',
      actions: [
        AppButton(
          label: 'Add Follow-up',
          compact: true,
          icon: Icons.add_comment_rounded,
          onPressed: vm.isBusy ? null : _add,
        ),
      ],
    );
  }

  Widget _body(MetaLeadFollowUpViewModel vm) {
    if (vm.followUps.isEmpty) {
      if (vm.state == ViewState.error) {
        return ErrorState(message: vm.errorMsg, onRetry: vm.reload);
      }
      if (vm.state != ViewState.success) {
        return const LoadingState(message: 'Loading follow-ups…');
      }
    }
    final items = vm.visible;
    if (items.isEmpty) {
      return EmptyState(
        icon: vm.tab == FollowUpTab.overdue
            ? Icons.celebration_rounded
            : Icons.forum_outlined,
        title: vm.search.isNotEmpty
            ? 'No follow-ups match your search'
            : (vm.tab == FollowUpTab.overdue
                  ? 'Nothing overdue'
                  : 'No ${vm.tab.label.toLowerCase()} follow-ups'),
        message: vm.tab == FollowUpTab.overdue && vm.search.isEmpty
            ? 'Great, the team is on track.'
            : null,
      );
    }
    return Column(
      children: [
        for (final f in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _FollowUpCard(
              followUp: f,
              onOpen: () => context.go(RouterNames.leadDetailsPath(f.leadId)),
              onComplete: () => _complete(f),
            ),
          ),
      ],
    );
  }
}

class _FollowUpCard extends StatelessWidget {
  const _FollowUpCard({
    required this.followUp,
    required this.onOpen,
    required this.onComplete,
  });

  final LeadFollowUp followUp;
  final VoidCallback onOpen;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final f = followUp;
    final overdue = f.isOverdue();
    final tone = _FollowUpTone.of(f, overdue);
    return AppCard(
      padding: EdgeInsets.zero,
      borderColor: tone.border,
      color: tone.tint,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(21, 16, 16, 16),
              child: LayoutBuilder(
                builder: (context, c) {
                  final wide = c.maxWidth >= 720;
                  final info = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          InkWell(
                            onTap: onOpen,
                            child: Text(
                              f.leadName,
                              style: AppTextTheme.style(
                                size: 14.5,
                                weight: FontWeight.w800,
                                color: AppColorData.primary,
                              ),
                            ),
                          ),
                          if (overdue)
                            const StatusBadge(
                              label: 'Overdue',
                              color: AppColorData.danger,
                              dense: true,
                              filled: true,
                            )
                          else if (f.isCompleted)
                            const StatusBadge(
                              label: 'Completed',
                              color: AppColorData.success,
                              icon: Icons.check_circle_rounded,
                              dense: true,
                            )
                          else if (f.isPending)
                            const StatusBadge(
                              label: 'Pending',
                              color: AppColorData.accent,
                              dense: true,
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        f.remarks,
                        style: AppTextTheme.style(
                          size: 12.5,
                          color: AppColorData.textPrimary,
                          height: 1.45,
                        ),
                      ),
                      if (f.isCompleted &&
                          (f.completionRemarks ?? '').isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Outcome: ${f.completionRemarks}',
                          style: AppTextTheme.style(
                            size: 11.5,
                            color: AppColorData.textSecondary,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 16,
                        runSpacing: 4,
                        children: [
                          _meta(
                            Icons.person_rounded,
                            'Assigned to ${f.assignedTo}',
                          ),
                          _meta(
                            Icons.edit_calendar_rounded,
                            'Logged by ${f.createdBy} · ${AppFormat.dateTime(f.createdAt)}',
                          ),
                        ],
                      ),
                    ],
                  );

                  final side = Column(
                    crossAxisAlignment: wide
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.start,
                    children: [
                      if (f.nextFollowUpDate != null && !f.isCompleted) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                tone.color.withValues(alpha: 0.14),
                                tone.color.withValues(alpha: 0.04),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: tone.color.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: wide
                                ? CrossAxisAlignment.end
                                : CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'NEXT FOLLOW-UP',
                                style: AppTextTheme.style(
                                  size: 10,
                                  weight: FontWeight.w700,
                                  color: AppColorData.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                AppFormat.friendlyDate(f.nextFollowUpDate!),
                                style: AppTextTheme.style(
                                  size: 15,
                                  weight: FontWeight.w800,
                                  color: tone.color,
                                ),
                              ),
                              Text(
                                AppFormat.date(f.nextFollowUpDate!),
                                style: AppTextTheme.style(
                                  size: 11,
                                  color: AppColorData.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          AppTonalButton(
                            label: 'View lead',
                            icon: Icons.person_search_rounded,
                            color: AppColorData.info,
                            onPressed: onOpen,
                          ),
                          if (f.isPending)
                            AppTonalButton(
                              label: 'Mark done',
                              icon: Icons.check_rounded,
                              color: AppColorData.success,
                              onPressed: onComplete,
                            ),
                        ],
                      ),
                    ],
                  );

                  final avatar = InitialsAvatar(name: f.leadName, size: 44);
                  if (wide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        avatar,
                        const SizedBox(width: 14),
                        Expanded(child: info),
                        const SizedBox(width: 20),
                        side,
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          avatar,
                          const SizedBox(width: 12),
                          Expanded(child: info),
                        ],
                      ),
                      const SizedBox(height: 14),
                      side,
                    ],
                  );
                },
              ),
            ),
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 5,
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: tone.gradient),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _meta(IconData icon, String text) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 14, color: AppColorData.textHint),
      const SizedBox(width: 5),
      Flexible(
        child: Text(
          text,
          style: AppTextTheme.style(
            size: 11,
            color: AppColorData.textSecondary,
          ),
        ),
      ),
    ],
  );
}

/// Per-state look of a follow-up card: accent colour, its gradient (stripe),
/// a soft tint for the card and a matching border.
class _FollowUpTone {
  const _FollowUpTone(this.color, this.end, this.tint, this.border);

  final Color color;
  final Color end;
  final Color tint;
  final Color border;

  LinearGradient get gradient => LinearGradient(
    colors: [color, end],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static _FollowUpTone of(LeadFollowUp f, bool overdue) {
    if (overdue) {
      return _FollowUpTone(
        AppColorData.danger,
        const Color(0xFFF97316),
        const Color(0xFFFFF5F3),
        AppColorData.danger.withValues(alpha: 0.35),
      );
    }
    if (f.isCompleted) {
      return _FollowUpTone(
        AppColorData.success,
        const Color(0xFF0D9488),
        const Color(0xFFF1FAF5),
        AppColorData.success.withValues(alpha: 0.30),
      );
    }
    return _FollowUpTone(
      AppColorData.primary,
      const Color(0xFF0EA5E9),
      const Color(0xFFF1F8FB),
      AppColorData.primary.withValues(alpha: 0.25),
    );
  }
}
