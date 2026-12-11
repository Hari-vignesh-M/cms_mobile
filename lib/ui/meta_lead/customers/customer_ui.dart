import 'package:flutter/material.dart';
import 'package:cms/common_widgets/widgets/common_status_badge.dart';
import 'package:cms/utils/components/color/app_color.dart';

/// Colour for a customer life-cycle stage, by name (Live, Trial, …).
Color customerStageColor(String? stage) {
  final s = (stage ?? '').toLowerCase();
  if (s.contains('live')) return AppColorData.success;
  if (s.contains('trial') || s.contains('pilot')) return AppColorData.info;
  if (s.contains('negotiation')) return AppColorData.warning;
  if (s.contains('discontinu') || s.contains('hold')) {
    return AppColorData.textSecondary;
  }
  return AppColorData.primary;
}

class CustomerStageBadge extends StatelessWidget {
  const CustomerStageBadge(this.stage, {super.key});
  final String? stage;

  @override
  Widget build(BuildContext context) => StatusBadge(
    label: stage ?? 'No stage',
    color: customerStageColor(stage),
    dense: true,
  );
}
