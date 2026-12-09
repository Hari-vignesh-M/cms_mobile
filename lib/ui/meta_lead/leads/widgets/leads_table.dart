import 'package:flutter/material.dart';
import 'package:cms/common_widgets/widgets/common_avatar.dart';
import 'package:cms/common_widgets/widgets/common_card.dart';
import 'package:cms/common_widgets/widgets/common_status_badge.dart';
import 'package:cms/data/models/meta_lead/lead_status.dart';
import 'package:cms/data/models/meta_lead/meta_lead_model.dart';
import 'package:cms/ui/meta_lead/leads/widgets/lead_status_menu.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

class LeadActions {
  const LeadActions({
    required this.onOpen,
    required this.onEdit,
    required this.onCall,
    required this.onStatus,
  });

  final void Function(MetaLead lead) onOpen;
  final void Function(MetaLead lead) onEdit;
  final void Function(MetaLead lead) onCall;
  final void Function(MetaLead lead, LeadStatus status) onStatus;
}

// Column widths double as flex values so the table stretches on wide screens
// and scrolls horizontally on narrow ones.
const _wEmail = 185.0;
const _wPhone = 140.0;
const _wName = 160.0;
const _wRooms = 65.0;
const _wProps = 75.0;
const _wDemo = 95.0;
const _wStatus = 140.0;
const _wLocation = 90.0;
const _wActions = 120.0;
const _tableMinWidth =
    40 +
    _wEmail +
    _wPhone +
    _wName +
    _wRooms +
    _wProps +
    _wDemo +
    _wStatus +
    _wLocation +
    _wActions;

/// Desktop / tablet listing.
class LeadsTable extends StatelessWidget {
  const LeadsTable({super.key, required this.leads, required this.actions});

  final List<MetaLead> leads;
  final LeadActions actions;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: LayoutBuilder(
          builder: (context, c) {
            final width = c.maxWidth < _tableMinWidth
                ? _tableMinWidth
                : c.maxWidth;
            final table = SizedBox(
              width: width,
              child: Column(
                children: [
                  const _HeaderRow(),
                  for (final lead in leads)
                    _DataRow(lead: lead, actions: actions),
                ],
              ),
            );
            if (c.maxWidth >= _tableMinWidth) return table;
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: table,
            );
          },
        ),
      ),
    );
  }
}

Widget _cell(
  double w,
  Widget child, {
  Alignment align = Alignment.centerLeft,
}) => Expanded(
  flex: w.toInt(),
  child: Align(alignment: align, child: child),
);

class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context) {
    Widget h(String t) => Text(
      t.toUpperCase(),
      maxLines: 3,
      style: AppTextTheme.style(
        size: 10.5,
        weight: FontWeight.w700,
        color: AppColorData.primary,
        height: 1.3,
      ),
    );
    return Container(
      color: AppColorData.primarySoft,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          _cell(_wEmail, h('Email')),
          _cell(_wPhone, h('Contact Number')),
          _cell(_wName, h('Contact Person Name')),
          _cell(_wRooms, h('No. of Rooms')),
          _cell(_wProps, h('No. of Properties')),
          _cell(_wDemo, h('Need to Schedule Demo')),
          _cell(_wStatus, h('Status')),
          _cell(_wLocation, h('Location')),
          SizedBox(
            width: _wActions,
            child: Align(alignment: Alignment.centerRight, child: h('Actions')),
          ),
        ],
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  const _DataRow({required this.lead, required this.actions});
  final MetaLead lead;
  final LeadActions actions;

  @override
  Widget build(BuildContext context) {
    final body = AppTextTheme.style(
      size: 12.5,
      color: AppColorData.textPrimary,
    );
    final soft = AppTextTheme.style(
      size: 12.5,
      color: AppColorData.textSecondary,
    );
    return InkWell(
      hoverColor: AppColorData.pageBg,
      onTap: () => actions.onOpen(lead),
      child: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColorData.divider)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            _cell(
              _wEmail,
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Text(
                  lead.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: soft,
                ),
              ),
            ),
            _cell(
              _wPhone,
              Tooltip(
                message: 'Call ${lead.phone}',
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => actions.onCall(lead),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 4,
                      horizontal: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.call_rounded,
                          size: 15,
                          color: AppColorData.success,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          lead.phone,
                          style: AppTextTheme.style(
                            size: 12.5,
                            weight: FontWeight.w600,
                            color: AppColorData.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            _cell(
              _wName,
              Row(
                children: [
                  InitialsAvatar(name: lead.name, size: 32),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lead.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextTheme.style(
                            size: 12.5,
                            weight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          AppFormat.date(lead.createdAt),
                          style: AppTextTheme.style(
                            size: 10.5,
                            color: AppColorData.textHint,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _cell(_wRooms, Text('${lead.rooms}', style: body)),
            _cell(_wProps, Text('${lead.properties}', style: body)),
            _cell(
              _wDemo,
              StatusBadge(
                label: lead.needDemo ? 'Yes' : 'No',
                color: lead.needDemo
                    ? AppColorData.success
                    : AppColorData.textHint,
                icon: lead.needDemo
                    ? Icons.check_circle_rounded
                    : Icons.remove_circle_outline_rounded,
                dense: true,
              ),
            ),
            _cell(_wStatus, LeadStatusBadge(lead.status, dense: true)),
            _cell(_wLocation, Text(lead.location, style: body)),
            SizedBox(
              width: _wActions,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    tooltip: 'View details',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => actions.onOpen(lead),
                    icon: const Icon(Icons.visibility_outlined, size: 19),
                  ),
                  IconButton(
                    tooltip: 'Edit lead',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => actions.onEdit(lead),
                    icon: const Icon(Icons.edit_outlined, size: 19),
                  ),
                  LeadStatusMenu(
                    lead: lead,
                    onSelected: (s) => actions.onStatus(lead, s),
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
