import 'package:flutter/material.dart';
import 'package:cms/common_widgets/widgets/common_status_badge.dart';
import 'package:cms/data/models/lead_inbox/lead_inbox_model.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// One colour per inbox stage, used by the board, chips and pills.
Color inboxStatusColor(InboxStatus s) => switch (s) {
  InboxStatus.newLead => AppColorData.info,
  InboxStatus.assigned => AppColorData.warning,
  InboxStatus.contacted => const Color(0xFF7C3AED),
  InboxStatus.converted => AppColorData.success,
  InboxStatus.notInterested => const Color(0xFF64748B),
};

IconData inboxStatusIcon(InboxStatus s) => switch (s) {
  InboxStatus.newLead => Icons.fiber_new_rounded,
  InboxStatus.assigned => Icons.person_pin_circle_outlined,
  InboxStatus.contacted => Icons.phone_in_talk_outlined,
  InboxStatus.converted => Icons.check_circle_outline_rounded,
  InboxStatus.notInterested => Icons.block_rounded,
};

class InboxStatusPill extends StatelessWidget {
  const InboxStatusPill(this.status, {super.key, this.dense = true});
  final InboxStatus status;
  final bool dense;

  @override
  Widget build(BuildContext context) => StatusBadge(
    label: status.label,
    color: inboxStatusColor(status),
    dense: dense,
  );
}

/// Where the enquiry came from (Facebook / Instagram / Meta / website…),
/// plus Paid / Organic and the Meta fetch state.
class InboxTags extends StatelessWidget {
  const InboxTags(this.lead, {super.key});
  final InboxLead lead;

  @override
  Widget build(BuildContext context) {
    final tags = <Widget>[
      if (lead.sourceLabel.isNotEmpty)
        StatusBadge(
          label: lead.sourceLabel,
          color: switch (lead.sourceLabel) {
            'Instagram' => const Color(0xFFDB2777),
            'Facebook' => const Color(0xFF1D4ED8),
            _ => AppColorData.primary,
          },
          icon: Icons.campaign_rounded,
          dense: true,
        ),
      if (lead.adType != null)
        StatusBadge(
          label: lead.adType!,
          color: lead.adType == 'Paid'
              ? AppColorData.warning
              : AppColorData.textSecondary,
          dense: true,
        ),
      if (lead.isPending)
        const StatusBadge(
          label: 'Waiting for details',
          color: AppColorData.warning,
          icon: Icons.hourglass_top_rounded,
          dense: true,
        ),
      if (lead.hasFailed)
        const StatusBadge(
          label: 'Details failed',
          color: AppColorData.danger,
          icon: Icons.error_outline_rounded,
          dense: true,
        ),
      if (lead.leadCode != null)
        StatusBadge(
          label: lead.leadCode!,
          color: AppColorData.success,
          dense: true,
        ),
    ];
    return Wrap(spacing: 6, runSpacing: 6, children: tags);
  }
}

/// "just now" / "5m ago" / "3h ago" / "2d ago" / "04 Dec".
String inboxTimeAgo(DateTime? d, {DateTime? now}) {
  if (d == null) return '';
  final diff = (now ?? DateTime.now()).difference(d);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  const m = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${d.day.toString().padLeft(2, '0')} ${m[d.month - 1]}';
}

class InboxSectionLabel extends StatelessWidget {
  const InboxSectionLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text.toUpperCase(),
      style: AppTextTheme.style(
        size: 11,
        weight: FontWeight.w800,
        color: AppColorData.textHint,
      ).copyWith(letterSpacing: 0.8),
    ),
  );
}
