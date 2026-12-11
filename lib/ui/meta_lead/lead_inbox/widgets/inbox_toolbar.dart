import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/toast_widget/app_toast.dart';
import 'package:cms/ui/meta_lead/lead_inbox/widgets/inbox_filter_sheet.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/viewModel/lead_inbox_view_model/lead_inbox_viewmodel.dart';

/// Search box + filter button shared by the Board and the Inbox list.
/// Typing waits 400 ms before reloading.
class InboxToolbar extends StatefulWidget {
  const InboxToolbar({super.key});

  @override
  State<InboxToolbar> createState() => _InboxToolbarState();
}

class _InboxToolbarState extends State<InboxToolbar> {
  late final TextEditingController _c = TextEditingController(
    text: context.read<LeadInboxViewModel>().filter.search,
  );
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _c.dispose();
    super.dispose();
  }

  void _changed(String v) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 400),
      () => context.read<LeadInboxViewModel>().setSearch(v),
    );
  }

  Future<void> _openFilters() async {
    final vm = context.read<LeadInboxViewModel>();
    final next = await showInboxFilterSheet(
      context,
      filter: vm.filter,
      options: vm.options,
    );
    if (next != null) await vm.applyFilter(next);
  }

  @override
  Widget build(BuildContext context) {
    final active = context.select<LeadInboxViewModel, int>(
      (v) => v.filter.activeCount,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 46,
              child: TextField(
                controller: _c,
                onChanged: _changed,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search name, phone, email, campaign',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  contentPadding: EdgeInsets.zero,
                  suffixIcon: _c.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            _c.clear();
                            context.read<LeadInboxViewModel>().setSearch('');
                            setState(() {});
                          },
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Badge(
            isLabelVisible: active > 0,
            label: Text('$active'),
            backgroundColor: AppColorData.primary,
            child: Material(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppColorData.border),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _openFilters,
                child: const SizedBox(
                  width: 46,
                  height: 46,
                  child: Icon(Icons.tune_rounded, color: AppColorData.primary),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tells the user when Meta is not feeding the inbox, and lets them sync.
class InboxMetaBanner extends StatelessWidget {
  const InboxMetaBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LeadInboxViewModel>();
    final cfg = vm.config;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        decoration: BoxDecoration(
          color: cfg.metaCanSync
              ? AppColorData.primarySoft
              : AppColorData.warning.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(
              cfg.metaCanSync ? Icons.sync_rounded : Icons.link_off_rounded,
              size: 18,
              color: cfg.metaCanSync
                  ? AppColorData.primary
                  : AppColorData.warning,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                cfg.metaCanSync
                    ? (cfg.pendingCount > 0
                          ? '${cfg.pendingCount} waiting for details from Meta'
                          : 'Meta Lead Ads connected')
                    : 'Meta is not connected on this server yet.',
                style: AppTextTheme.style(size: 12.5),
              ),
            ),
            if (cfg.metaCanSync && vm.canWrite)
              TextButton(
                onPressed: () async {
                  final r = await vm.syncMeta();
                  if (context.mounted) {
                    AppToast.show(context, r.message, isError: !r.ok);
                  }
                },
                child: const Text('Sync Meta'),
              ),
          ],
        ),
      ),
    );
  }
}
