import 'package:flutter/material.dart';
import 'package:cms/common_widgets/widgets/common_avatar.dart';
import 'package:cms/common_widgets/widgets/common_card.dart';
import 'package:cms/common_widgets/widgets/common_status_badge.dart';
import 'package:cms/data/models/crm_lead/crm_lead_model.dart';
import 'package:cms/ui/meta_lead/lead/lead_ui.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// One lead on the list: name + stage, contact, city, next follow-up, last
/// communication and owner. Mirrors the columns of the web list.
class LeadCard extends StatelessWidget {
  const LeadCard({
    super.key,
    required this.lead,
    required this.onTap,
    this.onCall,
  });

  final CrmLead lead;
  final VoidCallback onTap;
  final VoidCallback? onCall;

  @override
  Widget build(BuildContext context) {
    final chip = followUpChip(lead.nextFollowUp);
    final last = lead.lastCommunication;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InitialsAvatar(name: lead.name, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        lead.name,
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
                    if (lead.isMeta) ...[
                      const StatusBadge(
                        label: 'Meta',
                        color: AppColorData.primary,
                        dense: true,
                      ),
                      const SizedBox(width: 4),
                    ],
                    LeadStageBadge(lead.stage),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    lead.code,
                    if (lead.contactPerson != null) lead.contactPerson!,
                    if (lead.city != null) lead.city!,
                  ].where((e) => e.isNotEmpty).join(' · '),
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
                    Icon(Icons.event_rounded, size: 14, color: chip.color),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        chip.text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextTheme.style(
                          size: 12,
                          weight: FontWeight.w700,
                          color: chip.color,
                        ),
                      ),
                    ),
                  ],
                ),
                if (last != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (last.communicationDate != null)
                        AppFormat.date(last.communicationDate!),
                      last.communicationNotes,
                    ].whereType<String>().join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.style(
                      size: 11.5,
                      color: AppColorData.textHint,
                    ),
                  ),
                ],
                if (lead.leadGeneratedBy != null) ...[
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
                          lead.leadGeneratedBy!,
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
              ],
            ),
          ),
          if (onCall != null)
            IconButton(
              tooltip: 'Call ${lead.name}',
              onPressed: onCall,
              icon: const Icon(
                Icons.call_rounded,
                color: AppColorData.callButton,
              ),
            ),
        ],
      ),
    );
  }
}
