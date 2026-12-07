import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:legacy_native_prototype/models/domain_models.dart';
import 'package:legacy_native_prototype/theme/legacy_tokens.dart';
import 'package:legacy_native_prototype/widgets/career_arc_chart.dart';
import 'package:legacy_native_prototype/widgets/position_badge.dart';

/// Native iOS/Android "Peek & Pop" long-press scouting overlay with backdrop blur,
/// spring scale transition, Career Arc chart, and instant action triggers.
Future<void> showPlayerPeekOverlay(
  BuildContext context, {
  required HistoricalPlayer player,
  VoidCallback? onOpenFullProfile,
  VoidCallback? onCompare,
}) async {
  await HapticFeedback.mediumImpact();
  if (!context.mounted) return;

  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss player peek',
    barrierColor: Colors.black.withAlpha(140),
    transitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (dialogContext, _, __) {
      final palette = dialogContext.palette;
      return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Material(
              color: Colors.transparent,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 380),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: palette.surfaceCard,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: LegacyBrand.gold.withAlpha(115),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(130),
                      blurRadius: 36,
                      offset: const Offset(0, 18),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PositionBadge(position: player.position),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                player.name.toUpperCase(),
                                style: LegacyTypography.display(
                                  22,
                                  color: palette.fgStrong,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${player.teams} · ${player.era}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: palette.fg3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${player.careerFpts}',
                              style: LegacyTypography.stat(
                                20,
                                color: palette.goldText,
                              ),
                            ),
                            Text(
                              'FPTS',
                              style: LegacyTypography.display(
                                10,
                                color: palette.fg4,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      player.scoutingNote,
                      style: LegacyTypography.editorial(
                        13,
                        color: palette.fg2,
                      ),
                    ),
                    const SizedBox(height: 16),
                    CareerArcChart(points: player.careerArc, height: 118),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        if (onCompare != null) ...[
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.of(dialogContext).pop();
                                onCompare();
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: palette.fg1,
                                side: BorderSide(color: palette.border),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text('Compare'),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: FilledButton(
                            onPressed: () {
                              Navigator.of(dialogContext).pop();
                              onOpenFullProfile?.call();
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: LegacyBrand.navy,
                              foregroundColor: LegacyBrand.onAccent,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              onOpenFullProfile != null
                                  ? 'Full Scouting'
                                  : 'Done',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (_, anim, __, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}
