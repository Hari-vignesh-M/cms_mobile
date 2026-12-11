import 'package:flutter/material.dart';
import 'package:cms/common_widgets/widgets/common_avatar.dart';
import 'package:cms/common_widgets/widgets/common_card.dart';
import 'package:cms/data/models/lead_inbox/lead_inbox_model.dart';
import 'package:cms/ui/meta_lead/lead_inbox/widgets/inbox_ui.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// One enquiry on the board / list: who, which campaign, where from, who has
/// it and when it arrived. Tap opens the detail sheet; the call and pick-up
/// shortcuts save a trip into it.
class InboxLeadCard extends StatelessWidget {
  const InboxLeadCard({
    super.key,
    required this.lead,
    required this.onTap,
    this.onCall,
    this.onPickUp,
  });

  final InboxLead lead;
  final VoidCallback onTap;
  final VoidCallback? onCall;
  final VoidCallback? onPickUp;

  @override
  Widget build(BuildContext context) {
    final color = inboxStatusColor(lead.status);
    return Semantics(
      button: true,
      label: '${lead.displayName}, ${lead.status.label}',
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InitialsAvatar(name: lead.displayName, size: 42),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          lead.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextTheme.style(
                            size: 15,
                            weight: FontWeight.w800,
                            color: AppColorData.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InboxStatusPill(lead.status),
                    ],
                  ),
                  if (lead.companyName != null &&
                      lead.companyName != lead.displayName) ...[
                    const SizedBox(height: 2),
                    _line(lead.companyName!, Icons.business_rounded),
                  ],
                  if (lead.phone != null) ...[
                    const SizedBox(height: 2),
                    _line(lead.phone!, Icons.phone_outlined),
                  ],
                  if (lead.campaignLine.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    _line(lead.campaignLine, Icons.campaign_outlined),
                  ],
                  const SizedBox(height: 8),
                  InboxTags(lead),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.schedule_rounded, size: 14, color: color),
                      const SizedBox(width: 4),
                      Text(
                        inboxTimeAgo(lead.receivedDate),
                        style: AppTextTheme.style(
                          size: 11.5,
                          color: AppColorData.textHint,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        lead.isAssigned
                            ? Icons.person_rounded
                            : Icons.person_outline_rounded,
                        size: 14,
                        color: AppColorData.textHint,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          lead.assignedToName ?? 'Unassigned',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextTheme.style(
                            size: 11.5,
                            color: lead.isAssigned
                                ? AppColorData.textSecondary
                                : AppColorData.textHint,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (onPickUp != null || onCall != null) ...[
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (onPickUp != null)
                            _Shortcut(
                              label: 'Pick up',
                              icon: Icons.back_hand_outlined,
                              color: AppColorData.primary,
                              onTap: onPickUp!,
                            ),
                          if (onCall != null)
                            _Shortcut(
                              label: 'Call',
                              icon: Icons.call_rounded,
                              color: AppColorData.callButton,
                              onTap: onCall!,
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(String text, IconData icon) => Row(
    children: [
      Icon(icon, size: 13, color: AppColorData.textHint),
      const SizedBox(width: 5),
      Expanded(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.style(
            size: 12,
            color: AppColorData.textSecondary,
          ),
        ),
      ),
    ],
  );
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: color.withValues(alpha: 0.12),
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: AppTextTheme.style(
                size: 11.5,
                weight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
