import 'package:flutter/material.dart';
import 'package:cms/common_widgets/widgets/common_avatar.dart';
import 'package:cms/common_widgets/widgets/common_card.dart';
import 'package:cms/common_widgets/widgets/common_status_badge.dart';
import 'package:cms/data/models/meta_lead/meta_lead_model.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

class QuickActionsBar extends StatelessWidget {
  const QuickActionsBar({
    super.key,
    required this.onCall,
    required this.onEmail,
    required this.onEdit,
    required this.onSchedule,
    required this.onFollowUp,
    required this.onStatus,
    this.onWhatsApp,
    this.onSms,
  });

  final VoidCallback onCall;
  final VoidCallback onEmail;
  final VoidCallback onEdit;
  final VoidCallback onSchedule;
  final VoidCallback onFollowUp;
  final VoidCallback onStatus;
  final VoidCallback? onWhatsApp;
  final VoidCallback? onSms;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final compact = c.maxWidth < 640;
        if (!compact) return _wideButtons();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _ContactTile(
                    label: 'Call',
                    color: AppColorData.success,
                    onTap: onCall,
                    leading: const Icon(
                      Icons.call_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    gradient: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ContactTile(
                    label: 'WhatsApp',
                    color: const Color(0xFF22C55E),
                    onTap: onWhatsApp,
                    leading: Image.asset(
                      'assets/images/ic_whatsapp.png',
                      height: 26,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ContactTile(
                    label: 'Email',
                    color: AppColorData.info,
                    onTap: onEmail,
                    leading: Image.asset(
                      'assets/images/ic_mail.png',
                      height: 26,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ContactTile(
                    label: 'SMS',
                    color: AppColorData.accent,
                    onTap: onSms,
                    leading: Image.asset(
                      'assets/images/tile_contacted.png',
                      height: 26,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _action(
                    'Edit',
                    Icons.edit_rounded,
                    AppGradients.leads,
                    onEdit,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _action(
                    'Demo',
                    Icons.event_available_rounded,
                    AppGradients.demos,
                    onSchedule,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _action(
                    'Follow-up',
                    Icons.add_comment_rounded,
                    AppGradients.followUps,
                    onFollowUp,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _action(
                    'Status',
                    Icons.swap_horiz_rounded,
                    AppGradients.dashboard,
                    onStatus,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _action(String label, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.style(
                size: 10.5,
                weight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _wideButtons() {
    Widget btn(
      String label,
      IconData icon,
      VoidCallback onTap, {
      bool primary = false,
    }) {
      final style = ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
      );
      if (primary) {
        return ElevatedButton.icon(
          style: style,
          onPressed: onTap,
          icon: Icon(icon, size: 18),
          label: Text(label),
        );
      }
      return OutlinedButton.icon(
        style: style.copyWith(
          foregroundColor: const WidgetStatePropertyAll(AppColorData.primary),
        ),
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label),
      );
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        btn('Call Lead', Icons.call_rounded, onCall, primary: true),
        btn('Send Email', Icons.mail_rounded, onEmail),
        btn('Edit Lead', Icons.edit_rounded, onEdit),
        btn('Schedule Demo', Icons.event_available_rounded, onSchedule),
        btn('Add Follow-up', Icons.add_comment_rounded, onFollowUp),
        btn('Update Status', Icons.swap_horiz_rounded, onStatus),
      ],
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.label,
    required this.color,
    required this.leading,
    required this.onTap,
    this.gradient = false,
  });

  final String label;
  final Color color;
  final Widget leading;
  final VoidCallback? onTap;
  final bool gradient;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: gradient ? AppGradients.of(color) : null,
                color: gradient ? null : Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: leading,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.style(
                size: 10.5,
                weight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Top summary: avatar, name, status, key contact facts and quick actions.
class LeadHeroCard extends StatelessWidget {
  const LeadHeroCard({super.key, required this.lead, required this.actions});

  final MetaLead lead;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final phone = MediaQuery.sizeOf(context).width < 700;
    return AppCard(
      padding: EdgeInsets.all(phone ? 14 : 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InitialsAvatar(name: lead.name, size: phone ? 48 : 64),
              SizedBox(width: phone ? 12 : 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          lead.name,
                          style: AppTextTheme.style(
                            size: phone ? 17 : 21,
                            weight: FontWeight.w800,
                            color: AppColorData.primary,
                          ),
                        ),
                        LeadStatusBadge(lead.status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 18,
                      runSpacing: 4,
                      children: [
                        _fact(Icons.location_on_outlined, lead.location),
                        _fact(Icons.tag_rounded, lead.id),
                        _fact(
                          Icons.schedule_rounded,
                          'Created ${AppFormat.date(lead.createdAt)}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: phone ? 12 : 20),
          const Divider(height: 1),
          SizedBox(height: phone ? 12 : 18),
          actions,
        ],
      ),
    );
  }

  Widget _fact(IconData icon, String text) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 15, color: AppColorData.textHint),
      const SizedBox(width: 5),
      Text(
        text,
        style: AppTextTheme.style(size: 12, color: AppColorData.textSecondary),
      ),
    ],
  );
}
