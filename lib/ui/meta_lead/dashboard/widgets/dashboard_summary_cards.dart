import 'package:flutter/material.dart';
import 'package:cms/data/models/meta_lead/lead_dashboard_model.dart';
import 'package:cms/data/models/meta_lead/lead_status.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/color/lead_status_colors.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// The eight KPI tiles at the top of the dashboard.
class DashboardSummaryCards extends StatelessWidget {
  const DashboardSummaryCards({
    super.key,
    required this.data,
    required this.onTap,
  });

  final LeadDashboardData data;

  /// `null` means "Total Leads" (no status filter).
  final void Function(LeadStatus? status) onTap;

  @override
  Widget build(BuildContext context) {
    final tiles = <_Tile>[
      _Tile(
        'Total Leads',
        data.totalLeads,
        Icons.groups_rounded,
        AppColorData.primary,
        null,
        true,
      ),
      for (final s in LeadStatus.values)
        _Tile(
          switch (s) {
            LeadStatus.newLead => 'New Leads',
            LeadStatus.contacted => 'Contacted Leads',
            LeadStatus.converted => 'Converted Leads',
            LeadStatus.lost => 'Lost Leads',
            _ => s.label,
          },
          data.countOf(s),
          s.icon,
          s.color,
          s,
          false,
        ),
    ];

    return LayoutBuilder(
      builder: (context, c) {
        return _Overview(
          tiles: tiles,
          total: data.totalLeads,
          onTap: onTap,
          columns: c.maxWidth >= 640 ? 4 : 2,
          large: c.maxWidth >= 640,
        );
      },
    );
  }
}

class _Tile {
  const _Tile(
    this.label,
    this.value,
    this.icon,
    this.color,
    this.status,
    this.highlight,
  );
  final String label;
  final int value;
  final IconData icon;
  final Color color;
  final LeadStatus? status;
  final bool highlight;
}

/// Per-status look of a phone tile: pastel background + 3D image.
class _MobileLook {
  const _MobileLook(this.bg, this.image);
  final Color bg;
  final String image;
}

const _kTotalLook = _MobileLook(
  MobileUi.tileLavender,
  'assets/images/tile_total.png',
);

_MobileLook _lookFor(LeadStatus? s) => switch (s) {
  null => _kTotalLook,
  LeadStatus.newLead => const _MobileLook(
    MobileUi.tileMint,
    'assets/images/tile_new.png',
  ),
  LeadStatus.contacted => const _MobileLook(
    MobileUi.tileLilac,
    'assets/images/tile_contacted.png',
  ),
  LeadStatus.followUpRequired => const _MobileLook(
    MobileUi.tilePeach,
    'assets/images/tile_followup.png',
  ),
  LeadStatus.demoScheduled => const _MobileLook(
    MobileUi.tileRose,
    'assets/images/tile_demo.png',
  ),
  LeadStatus.demoCompleted => const _MobileLook(
    MobileUi.tilePale,
    'assets/images/tile_demo_done.png',
  ),
  LeadStatus.converted => const _MobileLook(
    MobileUi.tileMint,
    'assets/images/tile_converted.png',
  ),
  LeadStatus.lost => const _MobileLook(
    MobileUi.tileCoral,
    'assets/images/tile_lost.png',
  ),
};

/// Phone KPI block (Figma): one white card holding a 2-column grid of small
/// pastel tiles with a label, a number and a 3D image at the bottom-right.
class _Overview extends StatelessWidget {
  const _Overview({
    required this.tiles,
    required this.total,
    required this.onTap,
    required this.columns,
    required this.large,
  });

  final List<_Tile> tiles;
  final int total;
  final int columns;
  final bool large;
  final void Function(LeadStatus? status) onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColorData.border),
        boxShadow: const [
          BoxShadow(
            color: AppColorData.shadow,
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 2, 2, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lead Overview',
                  style: AppTextTheme.style(size: 20, weight: FontWeight.w800),
                ),
                Text(
                  'From new enquiries to conversions',
                  style: AppTextTheme.style(
                    size: 12.5,
                    color: AppColorData.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          LayoutBuilder(
            builder: (context, c) {
              const gap = 8.0;
              final w = (c.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final t in tiles)
                    SizedBox(
                      width: w,
                      child: _FigmaTile(
                        tile: t,
                        total: total,
                        large: large,
                        onTap: () => onTap(t.status),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _FigmaTile extends StatelessWidget {
  const _FigmaTile({
    required this.large,
    required this.tile,
    required this.total,
    required this.onTap,
  });

  final _Tile tile;
  final int total;
  final bool large;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = _lookFor(tile.status);
    final share = total == 0 ? 0 : (tile.value / total * 100);
    // Grow with the phone's font size (the app itself renders at 1.05x) so
    // large accessibility text never overflows the tile.
    final textScale = (MediaQuery.textScalerOf(context).scale(100) / 105).clamp(
      1.0,
      1.8,
    );
    return Material(
      color: look.bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          height: (large ? 104 : 82) * textScale + 20 * (textScale - 1),
          child: Stack(
            children: [
              Positioned(
                right: 4,
                bottom: 2,
                child: Image.asset(
                  look.image,
                  height: large ? 62 : 46,
                  fit: BoxFit.contain,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 9, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tile.label.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.style(
                        size: large ? 14.5 : 12.5,
                        weight: FontWeight.w700,
                        color: AppColorData.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${tile.value}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.style(
                        size: 22,
                        weight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${share.toStringAsFixed(0)}% of leads',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.style(
                        size: large ? 14.5 : 12,
                        weight: FontWeight.w700,
                        color: tile.color,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
