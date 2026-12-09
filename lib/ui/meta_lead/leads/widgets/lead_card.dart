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
import 'package:cms/utils/components/theme/textstyle.dart';

/// Mobile / small-tablet representation of one lead.
class LeadCard extends StatelessWidget {
  const LeadCard({super.key, required this.lead, required this.actions});

  final MetaLead lead;
  final LeadActions actions;

  Widget _line(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      children: [
        Icon(icon, size: 15, color: AppColorData.textHint),
        const SizedBox(width: 8),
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
    ),
  );

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      onTap: () => actions.onOpen(lead),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InitialsAvatar(name: lead.name, size: 42),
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
                        size: 14,
                        weight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      AppFormat.date(lead.createdAt),
                      style: AppTextTheme.style(
                        size: 11,
                        color: AppColorData.textHint,
                      ),
                    ),
                  ],
                ),
              ),
              LeadStatusBadge(lead.status, dense: true),
            ],
          ),
          const SizedBox(height: 8),
          _line(Icons.call_outlined, lead.phone),
          _line(Icons.mail_outline_rounded, lead.email),
          _line(Icons.location_on_outlined, lead.location),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StatusBadge(
                label: '${lead.rooms} ${lead.rooms == 1 ? 'room' : 'rooms'}',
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
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Call Lead',
                  icon: Icons.call_rounded,
                  color: AppColorData.success,
                  expand: true,
                  compact: true,
                  onPressed: () => actions.onCall(lead),
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                tooltip: 'View details',
                onPressed: () => actions.onOpen(lead),
                icon: const Icon(
                  Icons.visibility_outlined,
                  size: 20,
                  color: AppColorData.info,
                ),
              ),
              IconButton(
                tooltip: 'Edit lead',
                onPressed: () => actions.onEdit(lead),
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: Color(0xFFD97706),
                ),
              ),
              LeadStatusMenu(
                lead: lead,
                onSelected: (s) => actions.onStatus(lead, s),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
