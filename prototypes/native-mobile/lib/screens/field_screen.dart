import 'package:material_ui/material_ui.dart';
import 'package:legacy_native_prototype/models/domain_models.dart';
import 'package:legacy_native_prototype/state/app_controller.dart';
import 'package:legacy_native_prototype/theme/legacy_tokens.dart';
import 'package:legacy_native_prototype/widgets/field_canvas.dart';
import 'package:legacy_native_prototype/widgets/player_peek_overlay.dart';
import 'package:legacy_native_prototype/widgets/position_badge.dart';

enum _FieldDrawerMode { dugout, standings, trades, chat }

/// Native visual Field / Roster screen:
/// Displays an interactive Baseball Diamond or Football Formation canvas.
/// - Tap any player on the field -> Dugout & Waiver swap bottom sheet
/// - Long-press any player on the field -> Peek & Pop scouting overlay
/// - Toggle seamlessly between Dugout Bench, Standings, Trades, and League Chat
class FieldScreen extends StatefulWidget {
  const FieldScreen({
    required this.controller,
    required this.onShowMessage,
    super.key,
  });

  final AppController controller;
  final ValueChanged<String> onShowMessage;

  @override
  State<FieldScreen> createState() => _FieldScreenState();
}

class _FieldScreenState extends State<FieldScreen> {
  _FieldDrawerMode _drawerMode = _FieldDrawerMode.dugout;
  String? _highlightedSlot;
  final TextEditingController _chatCtrl = TextEditingController();

  @override
  void dispose() {
    _chatCtrl.dispose();
    super.dispose();
  }

  Future<void> _openSwapSheet(BuildContext context, RosterSlot starter) async {
    setState(() => _highlightedSlot = starter.slotLabel);
    final lg = widget.controller.activeLeague;
    final bench = lg.roster.where((s) => !s.isStarter).toList();
    final freeAgents = lg.freeAgentIds
        .map(widget.controller.playerById)
        .whereType<HistoricalPlayer>()
        .toList();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final palette = sheetCtx.palette;
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetCtx).size.height * 0.78,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            decoration: BoxDecoration(
              color: palette.surfacePanel,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              border: Border(top: BorderSide(color: palette.border)),
            ),
            child: SingleChildScrollView(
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
              Row(
                children: [
                  PositionBadge(position: starter.slotLabel),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SUB FOR ${starter.playerName.toUpperCase()}',
                          style: LegacyTypography.display(
                            18,
                            color: palette.fgStrong,
                          ),
                        ),
                        Text(
                          '${starter.liveNote} · ${starter.livePts.toStringAsFixed(1)} live pts',
                          style: TextStyle(fontSize: 12, color: palette.fg3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'DUGOUT BENCH',
                style: LegacyTypography.display(
                  11,
                  color: palette.fg4,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              for (final b in bench)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      final msg =
                          widget.controller.swapStarterWithBench(starter, b);
                      Navigator.of(sheetCtx).pop();
                      widget.onShowMessage(msg);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: palette.surfaceCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: palette.border),
                      ),
                      child: Row(
                        children: [
                          PositionBadge(position: b.position, compact: true),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  b.playerName,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: palette.fg1,
                                  ),
                                ),
                                Text(
                                  b.liveNote,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: palette.fg4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${b.projectedPts.toStringAsFixed(1)} proj',
                            style: LegacyTypography.stat(
                              13,
                              color: palette.goldText,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.swap_vert_rounded,
                            size: 18,
                            color: palette.goldText,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (freeAgents.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  'INSTANT WAIVER CLAIM',
                  style: LegacyTypography.display(
                    11,
                    color: palette.goldText,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                for (final fa in freeAgents.take(2))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        final msg = widget.controller
                            .claimFreeAgentIntoStarter(starter, fa.id);
                        Navigator.of(sheetCtx).pop();
                        if (msg != null) widget.onShowMessage(msg);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: palette.surfaceCard,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: LegacyBrand.gold.withAlpha(90),
                          ),
                        ),
                        child: Row(
                          children: [
                            PositionBadge(position: fa.position, compact: true),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                fa.name,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: palette.fg1,
                                ),
                              ),
                            ),
                            Text(
                              '+ CLAIM',
                              style: LegacyTypography.display(
                                12,
                                color: palette.goldText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
              ],
              ),
            ),
          ),
        );
      },
    );

    if (mounted) {
      setState(() => _highlightedSlot = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final leagues = widget.controller.leagues;
    final lg = widget.controller.activeLeague;
    final starters = lg.roster.where((r) => r.isStarter).toList();
    final bench = lg.roster.where((r) => !r.isStarter).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 112),
      children: [
        // League Sport Switcher Strip
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: leagues.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, idx) {
              final item = leagues[idx];
              final selected = idx == widget.controller.activeLeagueIndex;
              return GestureDetector(
                onTap: () => widget.controller.setActiveLeague(idx),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? LegacyBrand.navy : palette.surfacePanel,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: selected
                          ? LegacyBrand.gold.withAlpha(150)
                          : palette.border,
                    ),
                  ),
                  child: Text(
                    '${item.sport == SportKind.baseball ? '⚾' : '🏈'} ${item.name}',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: selected ? LegacyBrand.onAccent : palette.fg2,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),

        // Field Header Metrics
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lg.myTeamName.toUpperCase(),
                  style: LegacyTypography.display(22, color: palette.fgStrong),
                ),
                Text(
                  'Tap node to sub · Long-press to peek',
                  style: TextStyle(fontSize: 11.5, color: palette.fg4),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  lg.myLiveScore.toStringAsFixed(1),
                  style: LegacyTypography.stat(24, color: palette.goldText),
                ),
                Text(
                  'PROJ ${lg.myProjectedScore.toStringAsFixed(1)}',
                  style: LegacyTypography.display(10, color: palette.fg4),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Interactive Baseball Diamond / Football Formation Canvas!
        InteractiveFieldCanvas(
          sport: lg.sport,
          starters: starters,
          highlightedSlotLabel: _highlightedSlot,
          onTapSlot: (slot) => _openSwapSheet(context, slot),
          onLongPressSlot: (slot) {
            final p = widget.controller.playerById(slot.playerId);
            if (p != null) {
              showPlayerPeekOverlay(context, player: p);
            }
          },
        ),
        const SizedBox(height: 16),

        // Compact Native Segmented Control (Dugout / Standings / Trades / Chat)
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: palette.surfacePanel,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            children: [
              for (final mode in _FieldDrawerMode.values)
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _drawerMode = mode),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _drawerMode == mode
                            ? LegacyBrand.navy
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _modeLabel(mode, lg),
                        style: LegacyTypography.display(
                          11.5,
                          color: _drawerMode == mode
                              ? LegacyBrand.onAccent
                              : palette.fg3,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (_drawerMode == _FieldDrawerMode.dugout)
          _buildDugoutList(context, bench, starters),
        if (_drawerMode == _FieldDrawerMode.standings)
          _buildStandings(context, lg),
        if (_drawerMode == _FieldDrawerMode.trades) _buildTrades(context, lg),
        if (_drawerMode == _FieldDrawerMode.chat) _buildChat(context, lg),
      ],
    );
  }

  String _modeLabel(_FieldDrawerMode mode, LeagueModel lg) {
    switch (mode) {
      case _FieldDrawerMode.dugout:
        return 'DUGOUT';
      case _FieldDrawerMode.standings:
        return 'STANDINGS';
      case _FieldDrawerMode.trades:
        final pending =
            lg.trades.where((t) => t.status == TradeStatus.pending).length;
        return pending > 0 ? 'TRADES ($pending)' : 'TRADES';
      case _FieldDrawerMode.chat:
        return 'CHAT';
    }
  }

  Widget _buildDugoutList(
    BuildContext context,
    List<RosterSlot> bench,
    List<RosterSlot> starters,
  ) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final b in bench)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GestureDetector(
              onLongPress: () {
                final p = widget.controller.playerById(b.playerId);
                if (p != null) showPlayerPeekOverlay(context, player: p);
              },
              onTap: () {
                if (starters.isNotEmpty) {
                  _openSwapSheet(context, starters.first);
                }
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: palette.surfaceCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: palette.border),
                ),
                child: Row(
                  children: [
                    PositionBadge(position: b.position),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            b.playerName,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: palette.fg1,
                            ),
                          ),
                          Text(
                            b.liveNote,
                            style: TextStyle(fontSize: 12, color: palette.fg4),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          b.livePts.toStringAsFixed(1),
                          style: LegacyTypography.stat(
                            15,
                            color: palette.goldText,
                          ),
                        ),
                        Text(
                          'BENCH',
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

  Widget _buildStandings(BuildContext context, LeagueModel lg) {
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: palette.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < lg.standings.length; i++) ...[
            if (i > 0) Divider(height: 1, color: palette.outlineSubtle),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 24,
                    child: Text(
                      '${lg.standings[i].rank}',
                      style: LegacyTypography.stat(
                        14,
                        color: lg.standings[i].rank == 1
                            ? palette.goldText
                            : palette.fg4,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${lg.standings[i].teamName}${lg.standings[i].isMine ? ' ★' : ''}',
                      style: TextStyle(
                        fontWeight: lg.standings[i].isMine
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: palette.fg1,
                      ),
                    ),
                  ),
                  Text(
                    '${lg.standings[i].wins}-${lg.standings[i].losses}',
                    style: LegacyTypography.stat(13, color: palette.fg2),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 58,
                    child: Text(
                      lg.standings[i].pointsFor.toStringAsFixed(1),
                      textAlign: TextAlign.right,
                      style: LegacyTypography.stat(13, color: palette.fg3),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 28,
                    child: Text(
                      lg.standings[i].streak,
                      textAlign: TextAlign.right,
                      style: LegacyTypography.display(
                        12,
                        color: lg.standings[i].streak.startsWith('W')
                            ? palette.successFg
                            : palette.dangerFg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTrades(BuildContext context, LeagueModel lg) {
    final palette = context.palette;
    if (lg.trades.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: palette.surfacePanel,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: palette.border),
        ),
        child: Text(
          'No active trade offers in ${lg.name}.',
          style: TextStyle(color: palette.fg3),
        ),
      );
    }

    return Column(
      children: [
        for (final tr in lg.trades)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.surfaceCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: palette.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'OFFER FROM ${tr.fromTeam.toUpperCase()}',
                      style: LegacyTypography.display(
                        14,
                        color: palette.fgStrong,
                      ),
                    ),
                    Text(
                      'Fairness ${tr.fairnessScore}/100',
                      style: LegacyTypography.stat(
                        12,
                        color: palette.successFg,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _tradeBox(
                        context,
                        label: 'YOU RECEIVE',
                        items: tr.receivePlayers,
                        accent: palette.successFg,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _tradeBox(
                        context,
                        label: 'YOU SEND',
                        items: tr.sendPlayers,
                        accent: palette.dangerFg,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '“${tr.managerNote}”',
                  style: LegacyTypography.editorial(
                    12.5,
                    color: palette.fg3,
                    style: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 12),
                if (tr.status == TradeStatus.pending)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            widget.controller
                                .respondToTrade(tr.id, TradeStatus.declined);
                            widget.onShowMessage('Trade offer declined');
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: palette.dangerFg,
                            side: BorderSide(color: palette.dangerFg),
                          ),
                          child: const Text('Decline'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            widget.controller
                                .respondToTrade(tr.id, TradeStatus.accepted);
                            widget.onShowMessage(
                              'Trade accepted with ${tr.fromTeam}!',
                            );
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: LegacyBrand.navy,
                            foregroundColor: LegacyBrand.onAccent,
                          ),
                          child: const Text('Accept'),
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    tr.status == TradeStatus.accepted
                        ? '✓ TRADE ACCEPTED'
                        : '✕ TRADE DECLINED',
                    textAlign: TextAlign.center,
                    style: LegacyTypography.display(
                      13,
                      color: tr.status == TradeStatus.accepted
                          ? palette.successFg
                          : palette.dangerFg,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _tradeBox(
    BuildContext context, {
    required String label,
    required List<String> items,
    required Color accent,
  }) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: palette.surfaceSubtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.outlineSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: LegacyTypography.display(10, color: accent)),
          const SizedBox(height: 4),
          for (final item in items)
            Text(
              item,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: palette.fg1,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildChat(BuildContext context, LeagueModel lg) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final msg in lg.chat)
          Align(
            alignment: msg.isMe ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              constraints: const BoxConstraints(maxWidth: 290),
              decoration: BoxDecoration(
                color: msg.isMe ? LegacyBrand.navy : palette.surfaceCard,
                borderRadius: BorderRadius.circular(18),
                border: msg.isMe ? null : Border.all(color: palette.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${msg.sender} · ${msg.timestamp}',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: msg.isMe ? const Color(0xFF9CAAC5) : palette.fg4,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    msg.text,
                    style: TextStyle(
                      fontSize: 13,
                      color: msg.isMe ? LegacyBrand.onAccent : palette.fg1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _chatCtrl,
                style: TextStyle(color: palette.fg1, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Message ${lg.name}...',
                  hintStyle: TextStyle(color: palette.fg4),
                  filled: true,
                  fillColor: palette.surfacePanel,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: palette.border),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: () {
                widget.controller.sendLeagueMessage(_chatCtrl.text);
                _chatCtrl.clear();
              },
              style: IconButton.styleFrom(
                backgroundColor: LegacyBrand.navy,
                foregroundColor: LegacyBrand.onAccent,
              ),
              icon: const Icon(Icons.send_rounded, size: 18),
            ),
          ],
        ),
      ],
    );
  }
}
