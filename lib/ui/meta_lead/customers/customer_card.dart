import 'package:flutter/material.dart';
import 'package:cms/common_widgets/widgets/common_avatar.dart';
import 'package:cms/common_widgets/widgets/common_card.dart';
import 'package:cms/data/models/crm_customer/crm_customer_model.dart';
import 'package:cms/ui/meta_lead/customers/customer_ui.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// One customer on the list. Mirrors the web columns: client name, city,
/// life-cycle stage, salesperson, last communication.
class CustomerCard extends StatelessWidget {
  const CustomerCard({
    super.key,
    required this.customer,
    required this.stageName,
    required this.onTap,
    this.onCall,
    this.onMenu,
  });

  final Customer customer;
  final String? stageName;
  final VoidCallback onTap;
  final VoidCallback? onCall;

  /// The web's row menu (View, History, Edit, Delete).
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context) {
    final c = customer;
    final last = c.lastCommunication;
    final products = c.products
        .map((p) => p.productName)
        .whereType<String>()
        .toSet()
        .join(', ');
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InitialsAvatar(name: c.name, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        c.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextTheme.style(
                          size: 15,
                          weight: FontWeight.w800,
                          color: AppColorData.textPrimary,
                        ),
                      ),
                    ),
                    if (stageName != null) ...[
                      const SizedBox(width: 6),
                      CustomerStageBadge(stageName),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    c.code,
                    if (c.companyName != null) c.companyName!,
                    if (c.city != null) c.city!,
                  ].where((e) => e.isNotEmpty).join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.style(
                    size: 12,
                    color: AppColorData.textSecondary,
                  ),
                ),
                if (products.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        size: 14,
                        color: AppColorData.primary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          products,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextTheme.style(
                            size: 12,
                            weight: FontWeight.w700,
                            color: AppColorData.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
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
                if (c.convertedByName != null) ...[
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
                          c.convertedByName!,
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
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onMenu != null)
                IconButton(
                  tooltip: 'Actions',
                  visualDensity: VisualDensity.compact,
                  onPressed: onMenu,
                  icon: const Icon(
                    Icons.more_vert_rounded,
                    color: AppColorData.textSecondary,
                  ),
                ),
              if (onCall != null)
                IconButton(
                  tooltip: 'Call ${c.name}',
                  visualDensity: VisualDensity.compact,
                  onPressed: onCall,
                  icon: const Icon(
                    Icons.call_rounded,
                    color: AppColorData.callButton,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
