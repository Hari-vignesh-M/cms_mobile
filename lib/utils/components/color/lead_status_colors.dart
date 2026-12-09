import 'package:flutter/material.dart';
import 'package:cms/data/models/meta_lead/lead_status.dart';

/// Colour + icon for every [LeadStatus], so badges, charts and cards stay
/// visually consistent across the module.
extension LeadStatusUi on LeadStatus {
  Color get color {
    switch (this) {
      case LeadStatus.newLead:
        return const Color(0xFF2563EB);
      case LeadStatus.contacted:
        return const Color(0xFF0D9488);
      case LeadStatus.followUpRequired:
        return const Color(0xFFD97706);
      case LeadStatus.demoScheduled:
        return const Color(0xFF7C3AED);
      case LeadStatus.demoCompleted:
        return const Color(0xFFDB2777);
      case LeadStatus.converted:
        return const Color(0xFF16A34A);
      case LeadStatus.lost:
        return const Color(0xFFDC2626);
    }
  }

  Color get background => color.withValues(alpha: 0.12);

  IconData get icon {
    switch (this) {
      case LeadStatus.newLead:
        return Icons.fiber_new_rounded;
      case LeadStatus.contacted:
        return Icons.phone_in_talk_rounded;
      case LeadStatus.followUpRequired:
        return Icons.notification_important_rounded;
      case LeadStatus.demoScheduled:
        return Icons.event_available_rounded;
      case LeadStatus.demoCompleted:
        return Icons.task_alt_rounded;
      case LeadStatus.converted:
        return Icons.verified_rounded;
      case LeadStatus.lost:
        return Icons.cancel_rounded;
    }
  }
}
