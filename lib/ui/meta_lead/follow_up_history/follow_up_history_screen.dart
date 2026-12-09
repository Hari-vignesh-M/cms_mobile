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
            padding: EdgeInsets.all(pad),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1500),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PageHeader(
                      title: 'Follow-up History',
                      subtitle: 'Track every follow-up across all leads',
                      actions: [
                        AppButton(
                          label: 'Add Follow-up',
                          icon: Icons.add_comment_rounded,
                          onPressed: vm.isBusy ? null : _add,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        TabChips(
                          items: [
                            TabChipItem(
                              'Pending',
                              vm.countOf(FollowUpTab.pending),
                              color: AppColorData.accent,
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
    return AppCard(
      padding: const EdgeInsets.all(16),
      borderColor: overdue
          ? AppColorData.danger.withValues(alpha: 0.45)
          : AppColorData.border,
      color: overdue
          ? AppColorData.danger.withValues(alpha: 0.03)
          : Colors.white,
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
              const SizedBox(height: 10),
              Wrap(
                spacing: 16,
                runSpacing: 4,
                children: [
                  _meta(Icons.person_rounded, 'Assigned to ${f.assignedTo}'),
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
                Text(
                  'NEXT FOLLOW-UP',
                  style: AppTextTheme.style(
                    size: 10,
                    weight: FontWeight.w700,
                    color: AppColorData.textHint,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  AppFormat.friendlyDate(f.nextFollowUpDate!),
                  style: AppTextTheme.style(
                    size: 15,
                    weight: FontWeight.w800,
                    color: overdue ? AppColorData.danger : AppColorData.primary,
                  ),
                ),
                Text(
                  AppFormat.date(f.nextFollowUpDate!),
                  style: AppTextTheme.style(
                    size: 11,
                    color: AppColorData.textHint,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 38),
                    ),
                    onPressed: onOpen,
                    icon: const Icon(Icons.person_search_rounded, size: 17),
                    label: const Text('View lead'),
                  ),
                  if (f.isPending)
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 38),
                        backgroundColor: AppColorData.success,
                      ),
                      onPressed: onComplete,
                      icon: const Icon(Icons.check_rounded, size: 17),
                      label: const Text('Mark done'),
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
