import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:legacy_native_prototype/models/domain_models.dart';
import 'package:legacy_native_prototype/models/seed_data.dart';
import 'package:legacy_native_prototype/state/app_controller.dart';
import 'package:legacy_native_prototype/theme/legacy_tokens.dart';
import 'package:legacy_native_prototype/widgets/career_arc_chart.dart';
import 'package:legacy_native_prototype/widgets/player_peek_overlay.dart';
import 'package:legacy_native_prototype/widgets/position_badge.dart';

/// Historical Player Vault (MLB + NFL) with long-press Peek & Pop,
/// touch-scrubbable Career Arc detail pages, and side-by-side legend compare.
class VaultScreen extends StatefulWidget {
  const VaultScreen({
    required this.controller,
    required this.onShowMessage,
    super.key,
  });

  final AppController controller;
  final ValueChanged<String> onShowMessage;

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  SportKind _sport = SportKind.baseball;
  String _position = 'ALL';
  String _query = '';
  bool _sortDesc = true;

  void _openFullPlayer(BuildContext context, HistoricalPlayer player) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _PlayerDetailPage(
          player: player,
          controller: widget.controller,
          onCompare: () {
            widget.controller.toggleComparePlayer(player.id);
            widget.onShowMessage('Updated Compare tray');
          },
        ),
      ),
    );
  }

  void _openCompareModal(BuildContext context) {
    final ids = widget.controller.compareIds;
    final a = widget.controller.playerById(ids.first) ?? SeedData.players.first;
    final b = widget.controller
            .playerById(ids.length > 1 ? ids[1] : SeedData.players[1].id) ??
        SeedData.players[1];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final palette = sheetCtx.palette;
        final peakA = a.careerArc
            .map((e) => e.fantasyPoints)
            .reduce(math.max)
            .round();
        final peakB = b.careerArc
            .map((e) => e.fantasyPoints)
            .reduce(math.max)
            .round();

        return Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          decoration: BoxDecoration(
            color: palette.surfacePanel,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(top: BorderSide(color: palette.border)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'HEAD-TO-HEAD COMPARE',
                style: LegacyTypography.display(
                  20,
                  color: palette.fgStrong,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _compareHeaderCard(sheetCtx, a, highlighted: true),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _compareHeaderCard(sheetCtx, b, highlighted: false),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _compareBar(
                sheetCtx,
                label: 'CAREER FANTASY POINTS',
                valA: a.careerFpts,
                valB: b.careerFpts,
              ),
              const SizedBox(height: 12),
              _compareBar(
                sheetCtx,
                label: 'PEAK SINGLE-SEASON FPTS',
                valA: peakA,
                valB: peakB,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.of(sheetCtx).pop(),
                style: FilledButton.styleFrom(
                  backgroundColor: LegacyBrand.navy,
                  foregroundColor: LegacyBrand.onAccent,
                ),
                child: const Text('Close Comparison'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _compareHeaderCard(
    BuildContext context,
    HistoricalPlayer p, {
    required bool highlighted,
  }) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: highlighted ? LegacyBrand.gold.withAlpha(140) : palette.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PositionBadge(position: p.position, compact: true),
          const SizedBox(height: 6),
          Text(
            p.name.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: LegacyTypography.display(16, color: palette.fgStrong),
          ),
          Text(
            p.era,
            style: TextStyle(fontSize: 11, color: palette.fg4),
          ),
        ],
      ),
    );
  }

  Widget _compareBar(
    BuildContext context, {
    required String label,
    required int valA,
    required int valB,
  }) {
    final palette = context.palette;
    final maxVal = math.max(valA, math.max(valB, 1));
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$valA',
              style: LegacyTypography.stat(
                14,
                color: valA >= valB ? palette.goldText : palette.fg2,
              ),
            ),
            Text(label, style: LegacyTypography.display(11, color: palette.fg4)),
            Text(
              '$valB',
              style: LegacyTypography.stat(
                14,
                color: valB >= valA ? palette.goldText : palette.fg2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: FractionallySizedBox(
                  widthFactor: valA / maxVal,
                  child: Container(
                    height: 7,
                    decoration: BoxDecoration(
                      color: valA >= valB
                          ? LegacyBrand.gold
                          : LegacyBrand.navyLight,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: valB / maxVal,
                  child: Container(
                    height: 7,
                    decoration: BoxDecoration(
                      color: valB >= valA
                          ? LegacyBrand.gold
                          : LegacyBrand.navyLight,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final positions = _sport == SportKind.baseball
        ? const ['ALL', 'RF', 'CF', 'LF', 'SP', '1B', '2B', '3B', 'SS', 'C', 'DH']
        : const ['ALL', 'QB', 'RB', 'WR', 'TE', 'LB'];

    final list = SeedData.players
        .where((p) => p.sport == _sport)
        .where((p) => _position == 'ALL' || p.position == _position)
        .where(
          (p) =>
              _query.isEmpty ||
              p.name.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList()
      ..sort(
        (a, b) => _sortDesc
            ? b.careerFpts.compareTo(a.careerFpts)
            : a.careerFpts.compareTo(b.careerFpts),
      );

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 112),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HISTORICAL ARCHIVE',
                  style: LegacyTypography.display(
                    11,
                    color: palette.goldText,
                    letterSpacing: 1.4,
                  ),
                ),
                Text(
                  'PLAYER VAULT',
                  style: LegacyTypography.display(28, color: palette.fgStrong),
                ),
              ],
            ),
            SegmentedButton<SportKind>(
              segments: const [
                ButtonSegment(value: SportKind.baseball, label: Text('MLB')),
                ButtonSegment(value: SportKind.football, label: Text('NFL')),
              ],
              selected: {_sport},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() {
                _sport = s.first;
                _position = 'ALL';
              }),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Search + Sort + Compare
        Row(
          children: [
            Expanded(
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                style: TextStyle(color: palette.fg1, fontSize: 13),
                decoration: InputDecoration(
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 18,
                    color: palette.fg4,
                  ),
                  hintText: 'Search legends (long-press to peek)...',
                  hintStyle: TextStyle(color: palette.fg4),
                  filled: true,
                  fillColor: palette.surfacePanel,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: palette.border),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              onPressed: () => setState(() => _sortDesc = !_sortDesc),
              tooltip: 'Toggle sort order',
              style: IconButton.styleFrom(
                backgroundColor: palette.surfacePanel,
                foregroundColor: palette.fg1,
              ),
              icon: Icon(
                _sortDesc
                    ? Icons.arrow_downward_rounded
                    : Icons.arrow_upward_rounded,
                size: 18,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Position filter strip
        SizedBox(
          height: 34,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: positions.length,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (_, idx) {
              final pos = positions[idx];
              final selected = _position == pos;
              return GestureDetector(
                onTap: () => setState(() => _position = pos),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? LegacyBrand.navy : palette.surfacePanel,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: selected
                          ? LegacyBrand.gold.withAlpha(140)
                          : palette.border,
                    ),
                  ),
                  child: Text(
                    pos,
                    style: LegacyTypography.display(
                      11.5,
                      color: selected ? LegacyBrand.onAccent : palette.fg3,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),

        // Compare Quick Bar
        GestureDetector(
          onTap: () => _openCompareModal(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: palette.surfacePanel,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: LegacyBrand.gold.withAlpha(110)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Compare Two Legends Side-by-Side',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: palette.fg1,
                  ),
                ),
                Text(
                  'OPEN (${widget.controller.compareIds.length}/2) →',
                  style: LegacyTypography.display(12, color: palette.goldText),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Player Feed
        for (final p in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GestureDetector(
              onTap: () => _openFullPlayer(context, p),
              onLongPress: () => showPlayerPeekOverlay(
                context,
                player: p,
                onOpenFullProfile: () => _openFullPlayer(context, p),
                onCompare: () {
                  widget.controller.toggleComparePlayer(p.id);
                  widget.onShowMessage('Added ${p.name} to Compare');
                },
              ),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: palette.surfaceCard,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: palette.border),
                ),
                child: Row(
                  children: [
                    PositionBadge(position: p.position),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  p.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: palette.fgStrong,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                p.era,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: palette.fg4,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            p.headlineStats,
                            style: TextStyle(
                              fontSize: 12,
                              color: palette.fg3,
                              fontFeatures: LegacyTypography.tabular,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${p.careerFpts}',
                          style: LegacyTypography.stat(
                            16,
                            color: palette.goldText,
                          ),
                        ),
                        Text(
                          'FPTS',
                          style:
                              LegacyTypography.display(10, color: palette.fg4),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _PlayerDetailPage extends StatelessWidget {
  const _PlayerDetailPage({
    required this.player,
    required this.controller,
    required this.onCompare,
  });

  final HistoricalPlayer player;
  final AppController controller;
  final VoidCallback onCompare;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: palette.bg,
        foregroundColor: palette.fg1,
        title: Text(
          player.name.toUpperCase(),
          style: LegacyTypography.display(18, color: palette.fgStrong),
        ),
        actions: [
          TextButton(
            onPressed: onCompare,
            child: Text(
              '+ Compare',
              style: TextStyle(color: palette.goldText),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              PositionBadge(position: player.position),
              const SizedBox(width: 10),
              Text(
                '${player.teams} · ${player.era}',
                style: TextStyle(color: palette.fg3),
              ),
              const Spacer(),
              Text(
                '${player.careerFpts} FPTS',
                style: LegacyTypography.stat(20, color: palette.goldText),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            player.scoutingNote,
            style: LegacyTypography.editorial(14, color: palette.fg2),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (final entry in player.keyMetrics.entries)
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: palette.surfacePanel,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: palette.border),
                    ),
                    child: Column(
                      children: [
                        Text(
                          entry.key,
                          style:
                              LegacyTypography.display(10, color: palette.fg4),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          entry.value,
                          style: LegacyTypography.stat(
                            16,
                            color: palette.fgStrong,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.surfaceCard,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: palette.border),
            ),
            child: CareerArcChart(points: player.careerArc, height: 170),
          ),
          const SizedBox(height: 20),
          Text(
            'LANDMARK GAME LOGS',
            style: LegacyTypography.display(
              13,
              color: palette.fg3,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          for (final log in player.landmarkLogs)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.surfacePanel,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: palette.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${log.date} · ${log.opponent}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: palette.fg1,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          log.statLine,
                          style: LegacyTypography.editorial(
                            12.5,
                            color: palette.fg3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    log.fantasyPoints.toStringAsFixed(1),
                    style: LegacyTypography.stat(18, color: palette.goldText),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
