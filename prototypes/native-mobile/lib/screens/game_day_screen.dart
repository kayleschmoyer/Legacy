import 'package:material_ui/material_ui.dart';
import 'package:legacy_native_prototype/models/domain_models.dart';
import 'package:legacy_native_prototype/models/seed_data.dart';
import 'package:legacy_native_prototype/state/app_controller.dart';
import 'package:legacy_native_prototype/theme/legacy_tokens.dart';
import 'package:legacy_native_prototype/widgets/player_peek_overlay.dart';

/// Spatial "Game Day" hub: replaces uniform web card grids with a swipeable
/// editorial Matchup Deck, live scoreboard strip, and On This Day feature.
class GameDayScreen extends StatefulWidget {
  const GameDayScreen({
    required this.controller,
    required this.onJumpToField,
    required this.onJumpToWarRoom,
    required this.onShowMessage,
    super.key,
  });

  final AppController controller;
  final VoidCallback onJumpToField;
  final VoidCallback onJumpToWarRoom;
  final ValueChanged<String> onShowMessage;

  @override
  State<GameDayScreen> createState() => _GameDayScreenState();
}

class _GameDayScreenState extends State<GameDayScreen> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      viewportFraction: 0.9,
      initialPage: widget.controller.activeLeagueIndex,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _openCreateLeagueSheet(BuildContext context) async {
    final nameCtrl = TextEditingController();
    var sport = SportKind.baseball;
    var teams = 10;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final palette = sheetCtx.palette;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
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
                    const SizedBox(height: 16),
                    Text(
                      'NEW LEGACY LEAGUE',
                      style: LegacyTypography.display(
                        22,
                        color: palette.fgStrong,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        for (final sp in SportKind.values) ...[
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setSheetState(() => sport = sp),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: sport == sp
                                      ? LegacyBrand.navy
                                      : palette.surfaceCard,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: sport == sp
                                        ? LegacyBrand.gold.withAlpha(140)
                                        : palette.border,
                                  ),
                                ),
                                child: Text(
                                  sp == SportKind.baseball
                                      ? 'MLB BASEBALL'
                                      : 'NFL FOOTBALL',
                                  style: LegacyTypography.display(
                                    13,
                                    color: sport == sp
                                        ? LegacyBrand.onAccent
                                        : palette.fg2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (sp == SportKind.baseball)
                            const SizedBox(width: 10),
                        ],
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nameCtrl,
                      style: TextStyle(color: palette.fg1),
                      decoration: InputDecoration(
                        hintText: 'League name (e.g. Ebbets Field Legends)',
                        hintStyle: TextStyle(color: palette.fg4),
                        filled: true,
                        fillColor: palette.surfaceCard,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: palette.border),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        for (final count in [8, 10, 12]) ...[
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setSheetState(() => teams = count),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: teams == count
                                      ? LegacyBrand.gold.withAlpha(35)
                                      : palette.surfaceCard,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: teams == count
                                        ? LegacyBrand.gold
                                        : palette.border,
                                  ),
                                ),
                                child: Text(
                                  '$count TEAMS',
                                  style: LegacyTypography.display(
                                    12,
                                    color: teams == count
                                        ? palette.goldText
                                        : palette.fg2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (count != 12) const SizedBox(width: 8),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () {
                        widget.controller.createLeague(
                          name: nameCtrl.text,
                          sport: sport,
                          teamCount: teams,
                        );
                        Navigator.of(sheetCtx).pop();
                        widget.onShowMessage('League created & active!');
                        widget.onJumpToField();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: LegacyBrand.gold,
                        foregroundColor: LegacyBrand.onGold,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'CREATE LEAGUE',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    nameCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final leagues = widget.controller.leagues;
    final ruth = widget.controller.playerById('ruthba01')!;

    return ListView(
      padding: const EdgeInsets.only(top: 10, bottom: 112),
      children: [
        // Editorial Masthead
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TONIGHT ON LEGACY',
                      style: LegacyTypography.display(
                        11,
                        color: palette.goldText,
                        letterSpacing: 1.6,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'GAME DAY',
                      style: LegacyTypography.display(
                        34,
                        color: palette.fgStrong,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: () => _openCreateLeagueSheet(context),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('New League'),
                style: FilledButton.styleFrom(
                  backgroundColor: palette.surfaceCard,
                  foregroundColor: palette.fg1,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Horizontal Swipeable Broadcast Matchup Deck (Replaces uniform web card stack)
        SizedBox(
          height: 238,
          child: PageView.builder(
            controller: _pageController,
            itemCount: leagues.length,
            onPageChanged: widget.controller.setActiveLeague,
            itemBuilder: (context, index) {
              final league = leagues[index];
              final isBaseball = league.sport == SportKind.baseball;
              final myScore = league.myLiveScore;
              final leading = myScore >= league.opponentScore;

              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: GestureDetector(
                  onTap: () {
                    widget.controller.setActiveLeague(index);
                    widget.onJumpToField();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isBaseball
                            ? const [
                                Color(0xFF14243D),
                                Color(0xFF0E182B),
                                Color(0xFF153428),
                              ]
                            : const [
                                Color(0xFF1C2740),
                                Color(0xFF10192D),
                                Color(0xFF2B1822),
                              ],
                      ),
                      border: Border.all(
                        color: LegacyBrand.gold.withAlpha(90),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${league.name.toUpperCase()} · ${isBaseball ? 'MLB' : 'NFL'}',
                              style: LegacyTypography.display(
                                12,
                                color: LegacyBrand.goldLight,
                                letterSpacing: 1.1,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: league.phase == LeaguePhase.liveDraft
                                    ? LegacyBrand.seamRed
                                    : Colors.white.withAlpha(20),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                league.phaseBadge,
                                style: LegacyTypography.display(
                                  10,
                                  color: LegacyBrand.onAccent,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        // Giant Broadcast Scoreboard Numbers
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    league.myTeamName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFFDEE6FF),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    myScore.toStringAsFixed(1),
                                    style: LegacyTypography.stat(
                                      38,
                                      color: leading
                                          ? LegacyBrand.goldLight
                                          : LegacyBrand.onAccent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.only(bottom: 10),
                              child: Text(
                                'VS',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF8296CA),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    league.opponentTeamName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF9CAAC5),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    league.opponentScore.toStringAsFixed(1),
                                    style: LegacyTypography.stat(
                                      38,
                                      color: !leading
                                          ? LegacyBrand.seamRedLight
                                          : const Color(0xFFDEE6FF),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Win probability pulse strip
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: SizedBox(
                            height: 5,
                            child: Row(
                              children: [
                                Expanded(
                                  flex: league.winProbability,
                                  child: Container(color: LegacyBrand.gold),
                                ),
                                Expanded(
                                  flex: 100 - league.winProbability,
                                  child: Container(
                                    color: Colors.white.withAlpha(32),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Win Prob ${league.winProbability}% · ${league.record} (#${league.rank})',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF9CAAC5),
                                fontFeatures: LegacyTypography.tabular,
                              ),
                            ),
                            Text(
                              isBaseball
                                  ? 'Open Diamond →'
                                  : 'Open Formation →',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: LegacyBrand.goldLight,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),

        // Page dot indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(leagues.length, (i) {
            final active = i == widget.controller.activeLeagueIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: active ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: active ? LegacyBrand.gold : palette.border,
                borderRadius: BorderRadius.circular(99),
              ),
            );
          }),
        ),
        const SizedBox(height: 24),

        // Live Scoreboard Strip (Borderless Editorial Rows)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'LIVE SCOREBOARD',
                style: LegacyTypography.display(
                  13,
                  color: palette.fg3,
                  letterSpacing: 1.3,
                ),
              ),
              Text(
                'MLB & NFL',
                style: TextStyle(fontSize: 11.5, color: palette.fg4),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 82,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: SeedData.liveScores.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, idx) {
              final g = SeedData.liveScores[idx];
              final awayLead = g.awayScore > g.homeScore;
              final homeLead = g.homeScore > g.awayScore;
              return Container(
                width: 172,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: palette.surfacePanel,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: palette.border),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            g.statusLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: LegacyTypography.display(
                              10,
                              color: g.isLive ? palette.successFg : palette.fg4,
                            ),
                          ),
                        ),
                        if (g.isLive) ...[
                          const SizedBox(width: 6),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: palette.successFg,
                            ),
                          ),
                        ],
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          g.awayCode,
                          style: LegacyTypography.display(
                            15,
                            color: awayLead ? palette.goldText : palette.fg2,
                          ),
                        ),
                        Text(
                          '${g.awayScore}',
                          style: LegacyTypography.stat(
                            15,
                            color: awayLead ? palette.goldText : palette.fg2,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          g.homeCode,
                          style: LegacyTypography.display(
                            15,
                            color: homeLead ? palette.goldText : palette.fg2,
                          ),
                        ),
                        Text(
                          '${g.homeScore}',
                          style: LegacyTypography.stat(
                            15,
                            color: homeLead ? palette.goldText : palette.fg2,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),

        // On This Day Editorial Feature (Long-press or tap to Peek & Pop!)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ON THIS DAY IN THE ARCHIVE',
                style: LegacyTypography.display(
                  13,
                  color: palette.fg3,
                  letterSpacing: 1.3,
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => showPlayerPeekOverlay(
                  context,
                  player: ruth,
                ),
                onLongPress: () => showPlayerPeekOverlay(
                  context,
                  player: ruth,
                ),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: palette.surfacePanel,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: palette.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'MAY 21, 1930 · SHIBE PARK',
                            style: LegacyTypography.display(
                              11,
                              color: palette.goldText,
                              letterSpacing: 1.1,
                            ),
                          ),
                          Text(
                            '29.5 FPTS',
                            style: LegacyTypography.stat(
                              13,
                              color: palette.goldText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Babe Ruth’s Three-Homer Afternoon',
                        style: LegacyTypography.display(
                          22,
                          color: palette.fgStrong,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '3-for-4, 3 HR, 4 RBI, 3 R against the Philadelphia Athletics. Tap or long-press to peek his interactive Career Arc.',
                        style: LegacyTypography.editorial(
                          13,
                          color: palette.fg2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
