import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/toast_widget/app_toast.dart';
import 'package:cms/common_widgets/widgets/common_confirm_dialog.dart';
import 'package:cms/common_widgets/widgets/form_kit.dart';
import 'package:cms/data/models/crm_customer/crm_customer_model.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/ui/meta_lead/customers/customer_history_sheet.dart';
import 'package:cms/viewModel/access_view_model/access_viewmodel.dart';
import 'package:cms/viewModel/crm_customer_view_model/crm_customer_viewmodel.dart';

enum _CustomerAction { view, history, edit, delete }

/// The web's row menu on the customer list: View, History, Edit, Delete.
/// (Ticket and Billing belong to other web modules and are not in the app.)
Future<void> showCustomerActions(BuildContext context, Customer c) async {
  final access = context.read<AccessViewModel>();
  final action = await showActionSheet<_CustomerAction>(
    context,
    title: c.name,
    subtitle: c.code,
    actions: [
      const SheetAction(
        _CustomerAction.view,
        'View',
        Icons.visibility_outlined,
      ),
      const SheetAction(
        _CustomerAction.history,
        'History',
        Icons.history_rounded,
      ),
      if (access.canWrite(AccessMenu.customer))
        const SheetAction(_CustomerAction.edit, 'Edit', Icons.edit_outlined),
      if (access.canDelete(AccessMenu.customer))
        const SheetAction(
          _CustomerAction.delete,
          'Delete',
          Icons.delete_outline_rounded,
          danger: true,
        ),
    ],
  );
  if (action == null || !context.mounted) return;
  switch (action) {
    case _CustomerAction.view:
      context.go(RouterNames.customerDetailsPath('${c.id}'));
    case _CustomerAction.history:
      await showCustomerHistorySheet(context, c);
    case _CustomerAction.edit:
      context.go(RouterNames.customerEditPath('${c.id}'));
    case _CustomerAction.delete:
      await deleteCustomer(context, c);
  }
}

/// Confirm, delete, and when the customer has linked records offer the web's
/// "Remove all linked records & Delete".
Future<bool> deleteCustomer(BuildContext context, Customer c) async {
  final vm = context.read<CrmCustomerViewModel>();
  final ok = await showConfirmDialog(
    context,
    title: 'Delete customer?',
    message: 'Are you sure you want to delete this customer?\n${c.name}',
    confirmLabel: 'Delete',
    destructive: true,
    icon: Icons.delete_outline_rounded,
  );
  if (!ok || !context.mounted) return false;

  var r = await vm.delete(c);
  if (!context.mounted) return r.ok;
  if (!r.ok && r.linked.isNotEmpty) {
    final force = await showConfirmDialog(
      context,
      title: 'Customer has linked records',
      message:
          '${c.name} is linked to: ${r.linked.join(', ')}.\n\n'
          'Deleting will permanently remove the customer and all of these '
          'linked records. This cannot be undone.',
      confirmLabel: 'Remove all linked records & Delete',
      destructive: true,
      icon: Icons.link_off_rounded,
    );
    if (!force || !context.mounted) return false;
    r = await vm.delete(c, force: true);
    if (!context.mounted) return r.ok;
  }
  r.ok
      ? AppToast.success(context, r.message)
      : AppToast.error(context, r.message);
  return r.ok;
}
