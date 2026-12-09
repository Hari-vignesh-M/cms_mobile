import 'package:flutter/material.dart';
import 'package:cms/common_widgets/widgets/common_card.dart';
import 'package:cms/common_widgets/widgets/common_status_badge.dart';
import 'package:cms/data/models/meta_lead/meta_lead_model.dart';
import 'package:cms/ui/meta_lead/lead_details/widgets/detail_primitives.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';

class ContactInformationCard extends StatelessWidget {
  const ContactInformationCard({
    super.key,
    required this.lead,
    required this.onCall,
    required this.onEmail,
  });

  final MetaLead lead;
  final VoidCallback onCall;
  final VoidCallback onEmail;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Contact Information',
      accent: const Color(0xFF0EA5E9),
      icon: Icons.contact_phone_rounded,
      child: InfoGrid(
        children: [
          InfoTile(
            icon: Icons.person_rounded,
            label: 'Contact Person Name',
            value: lead.name,
          ),
          InfoTile(
            icon: Icons.mail_rounded,
            label: 'Email Address',
            value: lead.email,
            color: AppColorData.info,
            onTap: onEmail,
          ),
          InfoTile(
            icon: Icons.call_rounded,
            label: 'Contact Number',
            value: lead.phone,
            color: AppColorData.success,
            onTap: onCall,
          ),
          InfoTile(
            icon: Icons.location_on_rounded,
            label: 'Location',
            value: lead.location,
            color: const Color(0xFFEC4899),
          ),
        ],
      ),
    );
  }
}

class BusinessRequirementsCard extends StatelessWidget {
  const BusinessRequirementsCard({super.key, required this.lead});
  final MetaLead lead;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Business Requirements',
      accent: const Color(0xFF10B981),
      icon: Icons.business_center_rounded,
      child: InfoGrid(
        minColumnWidth: 180,
        children: [
          InfoTile(
            icon: Icons.bed_rounded,
            label: 'Number of Rooms',
            value: '${lead.rooms}',
            color: AppColorData.info,
          ),
          InfoTile(
            icon: Icons.apartment_rounded,
            label: 'Number of Properties',
            value: '${lead.properties}',
            color: const Color(0xFF7C3AED),
          ),
          InfoTile(
            icon: Icons.slideshow_rounded,
            label: 'Demo Requirement',
            color: AppColorData.warning,
            valueWidget: Align(
              alignment: Alignment.centerLeft,
              child: StatusBadge(
                label: lead.needDemo ? 'Demo needed' : 'No demo needed',
                color: lead.needDemo
                    ? AppColorData.success
                    : AppColorData.textHint,
                dense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LeadSourceCard extends StatelessWidget {
  const LeadSourceCard({super.key, required this.lead});
  final MetaLead lead;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Lead Information',
      accent: const Color(0xFFEC4899),
      icon: Icons.campaign_rounded,
      child: InfoGrid(
        children: [
          InfoTile(
            icon: Icons.public_rounded,
            label: 'Lead Source',
            value: 'Meta · ${lead.source}',
            color: AppColorData.info,
          ),
          InfoTile(
            icon: Icons.flag_rounded,
            label: 'Campaign Name',
            value: lead.campaignName,
            color: const Color(0xFFEC4899),
          ),
          InfoTile(
            icon: Icons.groups_2_rounded,
            label: 'Ad Set Name',
            value: lead.adSetName,
            color: const Color(0xFF7C3AED),
          ),
          InfoTile(
            icon: Icons.ads_click_rounded,
            label: 'Ad Name',
            value: lead.adName,
            color: AppColorData.warning,
          ),
          InfoTile(
            icon: Icons.event_rounded,
            label: 'Created Date',
            value: AppFormat.dateTime(lead.createdAt),
          ),
          InfoTile(
            icon: Icons.support_agent_rounded,
            label: 'Assigned To',
            value: lead.assignedTo ?? 'Unassigned',
            color: AppColorData.success,
          ),
        ],
      ),
    );
  }
}
