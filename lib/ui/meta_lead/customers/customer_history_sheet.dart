import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/widgets/form_kit.dart';
import 'package:cms/data/models/crm_customer/crm_customer_model.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/viewModel/crm_customer_view_model/crm_customer_viewmodel.dart';

/// Audit trail of a customer (`Customer/History/{id}`): who changed what.
Future<void> showCustomerHistorySheet(BuildContext context, Customer c) =>
    showAppSheet<void>(context, (_) => _HistorySheet(customer: c));

class _HistorySheet extends StatefulWidget {
  const _HistorySheet({required this.customer});
  final Customer customer;

  @override
  State<_HistorySheet> createState() => _HistorySheetState();
}

class _HistorySheetState extends State<_HistorySheet> {
  late final Future<List<CustomerHistoryEntry>> _future = context
      .read<CrmCustomerViewModel>()
      .history(widget.customer.id);

  Color _color(String action) {
    final a = action.toLowerCase();
    if (a.contains('creat') || a.contains('add')) return AppColorData.success;
    if (a.contains('delet') || a.contains('remov')) return AppColorData.danger;
    return AppColorData.primary;
  }

  @override
  Widget build(BuildContext context) => AppSheetFrame(
    title: 'History',
    subtitle: '${widget.customer.name} · ${widget.customer.code}',
    padBody: false,
    child: FutureBuilder<List<CustomerHistoryEntry>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final items = snap.data ?? const <CustomerHistoryEntry>[];
        if (snap.hasError || items.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(32),
            child: Center(
              child: Text(
                snap.hasError
                    ? 'Could not load the history.'
                    : 'No history yet for this customer.',
                style: AppTextTheme.style(color: AppColorData.textHint),
              ),
            ),
          );
        }
        return Column(
          children: [
            for (final e in items)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColorData.divider),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _color(e.action).withValues(alpha: .12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              e.action,
                              style: AppTextTheme.style(
                                size: 11.5,
                                weight: FontWeight.w700,
                                color: _color(e.action),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              [
                                if (e.entityType != null) e.entityType!,
                                if (e.entityId != null) '#${e.entityId}',
                              ].join(' '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextTheme.style(
                                size: 13.5,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (e.changedDate != null)
                            Text(
                              AppFormat.dateTime(e.changedDate!),
                              style: AppTextTheme.style(
                                size: 11.5,
                                color: AppColorData.textHint,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        e.fieldName != null
                            ? '${e.fieldName}: ${e.oldValue ?? '—'}  →  ${e.newValue ?? '—'}'
                            : (e.summary ?? '—'),
                        style: AppTextTheme.style(size: 13),
                      ),
                      if (e.changedBy != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          'by ${e.changedBy}',
                          style: AppTextTheme.style(
                            size: 12,
                            color: AppColorData.textHint,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}
