import 'package:flutter/material.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/widgets/common_avatar.dart';
import 'package:cms/common_widgets/widgets/common_card.dart';
import 'package:cms/common_widgets/widgets/common_status_badge.dart';
import 'package:cms/data/models/meta_lead/meta_lead_model.dart';
import 'package:cms/ui/meta_lead/leads/widgets/lead_status_menu.dart';
import 'package:cms/ui/meta_lead/leads/widgets/leads_table.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/color/lead_status_colors.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// Mobile / small-tablet representation of one lead.
///
/// Layout: status-coloured stripe, header (avatar, name, place · date, status),
/// a tinted contact panel, requirement chips and one action row.
class LeadCard extends StatelessWidget {
  const LeadCard({super.key, required this.lead, required this.actions});

  final MetaLead lead;
  final LeadActions actions;

  Widget _contact(IconData icon, String text, Color color) => Row(
    children: [
      Icon(icon, size: 17, color: color),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.style(
            size: 13,
            weight: FontWeight.w600,
            color: AppColorData.textPrimary,
          ),
        ),
      ),
    ],
  );

  Widget _action(IconData icon, Color color, String tip, VoidCallback onTap) =>
      Tooltip(
        message: tip,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: _actionBox(icon, color),
        ),
      );

  Widget _actionBox(IconData icon, Color color) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(icon, size: 20, color: color),
  );

  @override
  Widget build(BuildContext context) {
    final tone = lead.status.color;
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => actions.onOpen(lead),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 5,
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: AppGradients.fill(tone)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(19, 14, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ---- header ------------------------------------------
                  Row(
                    children: [
                      InitialsAvatar(name: lead.name, size: 46),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lead.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextTheme.style(
                                size: 15.5,
                                weight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_rounded,
                                  size: 13,
                                  color: Color(0xFFEC4899),
                                ),
                                const SizedBox(width: 3),
                                Flexible(
                                  child: Text(
                                    lead.location,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextTheme.style(
                                      size: 12,
                                      color: AppColorData.textSecondary,
                                    ),
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    '  ·  ${AppFormat.date(lead.createdAt)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextTheme.style(
                                      size: 12,
                                      color: AppColorData.textHint,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Shrinks (with ellipsis) before it can squeeze the name.
                      Flexible(
                        child: LeadStatusBadge(lead.status, dense: true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // ---- contact panel -----------------------------------
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: tone.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        _contact(
                          Icons.call_rounded,
                          lead.phone,
                          AppColorData.success,
                        ),
                        const SizedBox(height: 10),
                        _contact(
                          Icons.mail_rounded,
                          lead.email,
                          AppColorData.info,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // ---- requirement chips -------------------------------
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      StatusBadge(
                        label:
                            '${lead.rooms} ${lead.rooms == 1 ? 'room' : 'rooms'}',
                        color: AppColorData.info,
                        icon: Icons.bed_rounded,
                        dense: true,
                      ),
                      StatusBadge(
                        label:
                            '${lead.properties} ${lead.properties == 1 ? 'property' : 'properties'}',
                        color: const Color(0xFF7C3AED),
                        icon: Icons.apartment_rounded,
                        dense: true,
                      ),
                      StatusBadge(
                        label: lead.needDemo ? 'Demo: Yes' : 'Demo: No',
                        color: lead.needDemo
                            ? AppColorData.success
                            : AppColorData.textHint,
                        icon: Icons.slideshow_rounded,
                        dense: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // ---- actions -----------------------------------------
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Call Lead',
                          icon: Icons.call_rounded,
                          color: AppColorData.callButton,
                          expand: true,
                          compact: true,
                          onPressed: () => actions.onCall(lead),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _action(
                        Icons.visibility_rounded,
                        AppColorData.info,
                        'View details',
                        () => actions.onOpen(lead),
                      ),
                      const SizedBox(width: 8),
                      _action(
                        Icons.edit_rounded,
                        const Color(0xFFD97706),
                        'Edit lead',
                        () => actions.onEdit(lead),
                      ),
                      const SizedBox(width: 8),
                      LeadStatusMenu(
                        lead: lead,
                        onSelected: (s) => actions.onStatus(lead, s),
                        child: _actionBox(
                          Icons.swap_horiz_rounded,
                          const Color(0xFF7C3AED),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
