import 'package:material_ui/material_ui.dart';
import 'package:legacy_native_prototype/state/app_controller.dart';
import 'package:legacy_native_prototype/theme/legacy_tokens.dart';
import 'package:legacy_native_prototype/widgets/position_badge.dart';

/// Expandable Dynamic Island / Android Live Update surface pinned at the top of
/// the shell. Mirrors the SwiftUI `LegacyLiveActivityWidget` so users can monitor
/// live draft picks & matchup scores and trigger one-tap Quick Draft from anywhere.
class DynamicLiveIsland extends StatelessWidget {
  const DynamicLiveIsland({
    required this.controller,
    required this.onJumpToWarRoom,
    required this.onQuickDraftMessage,
    super.key,
  });

  final AppController controller;
  final VoidCallback onJumpToWarRoom;
  final ValueChanged<String> onQuickDraftMessage;

  String _formatClock(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final expanded = controller.islandExpanded;
    final onClock = controller.isOnTheClock;
    final queueTop = controller.draftQueue.isNotEmpty
        ? controller.playerById(controller.draftQueue.first)
        : (controller.availableDraftPlayers.isNotEmpty
            ? controller.availableDraftPlayers.first
            : null);

    return GestureDetector(
      onTap: controller.toggleIsland,
      child: AnimatedContainer(
        duration: Duration(milliseconds: controller.reduceMotion ? 100 : 280),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        padding: EdgeInsets.symmetric(
          horizontal: expanded ? 16 : 14,
          vertical: expanded ? 14 : 9,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF090D16),
          borderRadius: BorderRadius.circular(expanded ? 26 : 999),
          border: Border.all(
            color: onClock
                ? LegacyBrand.seamRed.withAlpha(175)
                : LegacyBrand.gold.withAlpha(120),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(120),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: onClock
                        ? LegacyBrand.seamRedLight
                        : LegacyBrand.goldLight,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    onClock
                        ? 'LIVE DRAFT · RD ${controller.draftRound} PK ${controller.draftPick} · YOUR PICK'
                        : 'AI MANAGER PICKING · RD ${controller.draftRound}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: LegacyTypography.display(
                      12,
                      color: LegacyBrand.onAccent,
                      letterSpacing: 0.9,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _formatClock(controller.draftSecondsRemaining),
                  style: LegacyTypography.stat(
                    13,
                    color: controller.draftSecondsRemaining <= 20
                        ? LegacyBrand.seamRedLight
                        : LegacyBrand.goldLight,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  expanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: const Color(0xFF9CAAC5),
                ),
              ],
            ),
            if (expanded) ...[
              const SizedBox(height: 12),
              Divider(height: 1, color: Colors.white.withAlpha(24)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'TOP QUEUED TARGET',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                            color: Color(0xFF9CAAC5),
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (queueTop != null)
                          Row(
                            children: [
                              PositionBadge(
                                position: queueTop.position,
                                compact: true,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  queueTop.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: LegacyBrand.onAccent,
                                  ),
                                ),
                              ),
                            ],
                          )
                        else
                          const Text(
                            'Draft pool complete',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF9CAAC5),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  if (queueTop != null && onClock)
                    FilledButton(
                      onPressed: () {
                        final msg = controller.draftPlayer(queueTop.id);
                        if (msg != null) onQuickDraftMessage(msg);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: LegacyBrand.seamRed,
                        foregroundColor: LegacyBrand.onAccent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Quick Pick'),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${controller.activeLeague.name} · ${controller.activeLeague.myLiveScore.toStringAsFixed(1)} – ${controller.activeLeague.opponentScore.toStringAsFixed(1)}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF9CAAC5),
                      fontFeatures: LegacyTypography.tabular,
                    ),
                  ),
                  GestureDetector(
                    onTap: onJumpToWarRoom,
                    child: const Text(
                      'Open War Room →',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: LegacyBrand.goldLight,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
