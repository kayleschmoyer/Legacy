import 'package:material_ui/material_ui.dart';
import 'package:legacy_native_prototype/state/app_controller.dart';
import 'package:legacy_native_prototype/theme/legacy_tokens.dart';
import 'package:legacy_native_prototype/widgets/career_arc_chart.dart';
import 'package:legacy_native_prototype/widgets/player_peek_overlay.dart';
import 'package:legacy_native_prototype/widgets/position_badge.dart';

enum _WarRoomMode { liveDraft, whoAmI }

/// Native gesture-driven War Room:
/// 1) Swipeable Live Draft Big-Board Deck (Swipe RIGHT to Draft, LEFT to Pass)
/// 2) Playable "Who Am I?" tactile heritage clue-card minigame
class WarRoomScreen extends StatefulWidget {
  const WarRoomScreen({
    required this.controller,
    required this.onShowMessage,
    super.key,
  });

  final AppController controller;
  final ValueChanged<String> onShowMessage;

  @override
  State<WarRoomScreen> createState() => _WarRoomScreenState();
}

class _WarRoomScreenState extends State<WarRoomScreen> {
  _WarRoomMode _mode = _WarRoomMode.liveDraft;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 112),
      children: [
        // Top Segmented Switch: Live Draft Deck vs Playable Who Am I?
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: palette.surfacePanel,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _mode = _WarRoomMode.liveDraft),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _mode == _WarRoomMode.liveDraft
                          ? LegacyBrand.seamRed
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'LIVE DRAFT DECK',
                      style: LegacyTypography.display(
                        12.5,
                        color: _mode == _WarRoomMode.liveDraft
                            ? LegacyBrand.onAccent
                            : palette.fg3,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _mode = _WarRoomMode.whoAmI),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _mode == _WarRoomMode.whoAmI
                          ? LegacyBrand.navy
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'WHO AM I? TRIVIA',
                      style: LegacyTypography.display(
                        12.5,
                        color: _mode == _WarRoomMode.whoAmI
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
        const SizedBox(height: 16),
        if (_mode == _WarRoomMode.liveDraft)
          _buildDraftDeck(context)
        else
          _buildWhoAmI(context),
      ],
    );
  }

  Widget _buildDraftDeck(BuildContext context) {
    final palette = context.palette;
    final ctrl = widget.controller;
    final available = ctrl.availableDraftPlayers;
    final topCard = available.isNotEmpty ? available.first : null;
    final myPicks = ctrl.draftPicks.where((p) => p.isMine).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // On-the-clock status header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ctrl.isOnTheClock
                      ? 'YOUR TURN · SWIPE RIGHT TO DRAFT'
                      : 'AI MANAGERS PICKING...',
                  style: LegacyTypography.display(
                    11.5,
                    color: ctrl.isOnTheClock
                        ? LegacyBrand.seamRedLight
                        : palette.goldText,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'ROUND ${ctrl.draftRound} · PICK ${ctrl.draftPick}',
                  style: LegacyTypography.display(26, color: palette.fgStrong),
                ),
              ],
            ),
            FilterChip(
              label: Text(ctrl.autoPick ? 'Auto-Pick ON' : 'Auto-Pick'),
              selected: ctrl.autoPick,
              onSelected: (_) => ctrl.toggleAutoPick(),
              selectedColor: LegacyBrand.navy,
              checkmarkColor: LegacyBrand.goldLight,
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Tactile Swipeable Big-Board Scouting Card!
        if (topCard != null)
          Dismissible(
            key: ValueKey('draft_card_${topCard.id}_${ctrl.draftPicks.length}'),
            direction: ctrl.isOnTheClock
                ? DismissDirection.horizontal
                : DismissDirection.endToStart,
            confirmDismiss: (direction) async {
              if (direction == DismissDirection.startToEnd) {
                final msg = ctrl.draftPlayer(topCard.id);
                if (msg != null) widget.onShowMessage(msg);
                return false;
              } else {
                ctrl.passOnDraftPlayer(topCard.id);
                widget.onShowMessage('Passed on ${topCard.name}');
                return false;
              }
            },
            background: Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.only(left: 24),
              decoration: BoxDecoration(
                color: LegacyBrand.seamRed,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Text(
                'DRAFT NOW →',
                style: LegacyTypography.display(
                  20,
                  color: LegacyBrand.onAccent,
                ),
              ),
            ),
            secondaryBackground: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 24),
              decoration: BoxDecoration(
                color: palette.surfaceRaised,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Text(
                '← PASS',
                style: LegacyTypography.display(20, color: palette.fg3),
              ),
            ),
            child: GestureDetector(
              onLongPress: () =>
                  showPlayerPeekOverlay(context, player: topCard),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: palette.surfaceCard,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: ctrl.isOnTheClock
                        ? LegacyBrand.gold.withAlpha(130)
                        : palette.border,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            PositionBadge(position: topCard.position),
                            const SizedBox(width: 8),
                            Text(
                              '${topCard.teams} · ${topCard.era}',
                              style: TextStyle(
                                fontSize: 12,
                                color: palette.fg3,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${topCard.careerFpts} FPTS',
                          style: LegacyTypography.stat(
                            15,
                            color: palette.goldText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      topCard.name.toUpperCase(),
                      style: LegacyTypography.display(
                        32,
                        color: palette.fgStrong,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      topCard.headlineStats,
                      style: LegacyTypography.stat(13, color: palette.fg2),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      topCard.scoutingNote,
                      style: LegacyTypography.editorial(
                        13,
                        color: palette.fg3,
                      ),
                    ),
                    const SizedBox(height: 14),
                    CareerArcChart(points: topCard.careerArc, height: 112),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              ctrl.passOnDraftPlayer(topCard.id);
                              widget.onShowMessage('Passed on ${topCard.name}');
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                            label: const Text('Pass'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: palette.fg2,
                              side: BorderSide(color: palette.border),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: FilledButton.icon(
                            onPressed: ctrl.isOnTheClock
                                ? () {
                                    final msg = ctrl.draftPlayer(topCard.id);
                                    if (msg != null) widget.onShowMessage(msg);
                                  }
                                : null,
                            icon: const Icon(Icons.bolt_rounded, size: 18),
                            label: Text(
                              ctrl.isOnTheClock
                                  ? 'DRAFT ${topCard.name.split(' ').last.toUpperCase()}'
                                  : 'WAITING...',
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: LegacyBrand.seamRed,
                              foregroundColor: LegacyBrand.onAccent,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: palette.surfacePanel,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Text(
                  'ALL TARGETS REVIEWED',
                  style: LegacyTypography.display(18, color: palette.fgStrong),
                ),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: ctrl.resetPassedDraftDeck,
                  child: const Text('Restore Passed Players'),
                ),
              ],
            ),
          ),

        const SizedBox(height: 20),

        // Your Drafted Club Strip
        Text(
          'YOUR DRAFTED CLUB (${myPicks.length})',
          style: LegacyTypography.display(
            12,
            color: palette.goldText,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 66,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: myPicks.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final pk = myPicks[i];
              return Container(
                width: 146,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: palette.surfacePanel,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: LegacyBrand.gold.withAlpha(110),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        PositionBadge(position: pk.position, compact: true),
                        Text(
                          'R${pk.round}·P${pk.overallPick}',
                          style: LegacyTypography.stat(11, color: palette.fg4),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      pk.playerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: palette.fg1,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildWhoAmI(BuildContext context) {
    final palette = context.palette;
    final ctrl = widget.controller;
    final puzzle = ctrl.currentPuzzle;
    final potentialPts = (600 - ctrl.whoAmICluesRevealed * 100).clamp(100, 500);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MYSTERY LEGEND #${ctrl.whoAmIIndex + 1}',
                  style: LegacyTypography.display(
                    12,
                    color: palette.goldText,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  'WHO AM I?',
                  style: LegacyTypography.display(28, color: palette.fgStrong),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: palette.surfacePanel,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: palette.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'BEST ${ctrl.whoAmIBestScore}',
                    style: LegacyTypography.display(10, color: palette.fg4),
                  ),
                  Text(
                    '${ctrl.whoAmISolved ? ctrl.whoAmILastScore : potentialPts} PTS',
                    style: LegacyTypography.stat(16, color: palette.goldText),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Progressive Heritage Index Cards
        for (var i = 0; i < ctrl.whoAmICluesRevealed; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.surfaceCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: palette.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CLUE ${i + 1} OF ${puzzle.clues.length}',
                  style: LegacyTypography.display(
                    11,
                    color: palette.goldText,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  puzzle.clues[i],
                  style: LegacyTypography.editorial(13.5, color: palette.fg1),
                ),
              ],
            ),
          ),

        if (!ctrl.whoAmISolved) ...[
          if (ctrl.whoAmICluesRevealed < puzzle.clues.length)
            OutlinedButton(
              onPressed: ctrl.revealNextClue,
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.goldText,
                side: BorderSide(color: LegacyBrand.gold.withAlpha(130)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Reveal Next Clue (-100 pts)'),
            ),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.5,
            children: [
              for (final choice in puzzle.choices)
                FilledButton(
                  onPressed: ctrl.whoAmIWrongGuesses.contains(choice)
                      ? null
                      : () {
                          final hit = ctrl.submitWhoAmIGuess(choice);
                          widget.onShowMessage(
                            hit
                                ? 'Correct! ${puzzle.answerName} (+${ctrl.whoAmILastScore} pts)'
                                : 'Not $choice — clue unlocked',
                          );
                        },
                  style: FilledButton.styleFrom(
                    backgroundColor: ctrl.whoAmIWrongGuesses.contains(choice)
                        ? palette.dangerSoft
                        : palette.surfaceCard,
                    foregroundColor: palette.fg1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: palette.border),
                    ),
                  ),
                  child: Text(
                    choice,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
        ] else
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: palette.successSoft,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: palette.successFg.withAlpha(130)),
            ),
            child: Column(
              children: [
                Text(
                  'SOLVED — ${puzzle.answerName.toUpperCase()}!',
                  style: LegacyTypography.display(20, color: palette.successFg),
                ),
                const SizedBox(height: 6),
                Text(
                  'Scored ${ctrl.whoAmILastScore} pts with ${ctrl.whoAmICluesRevealed} clue(s).',
                  style: TextStyle(color: palette.fg1),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: ctrl.nextWhoAmIPuzzle,
                  style: FilledButton.styleFrom(
                    backgroundColor: LegacyBrand.navy,
                    foregroundColor: LegacyBrand.onAccent,
                  ),
                  child: const Text('Next Mystery Legend →'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
