import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:legacy_native_prototype/models/domain_models.dart';
import 'package:legacy_native_prototype/theme/legacy_tokens.dart';

/// Interactive Baseball Diamond & Football Gridiron roster canvas.
/// Renders mowed stadium turf, chalk lines, and positioned player medallions.
/// - Tap a player medallion on the field to open the Dugout Swap / Waiver sheet.
/// - Long-press any player medallion to Peek & Pop their full scouting card.
class InteractiveFieldCanvas extends StatelessWidget {
  const InteractiveFieldCanvas({
    required this.sport,
    required this.starters,
    required this.onTapSlot,
    required this.onLongPressSlot,
    this.highlightedSlotLabel,
    super.key,
  });

  final SportKind sport;
  final List<RosterSlot> starters;
  final ValueChanged<RosterSlot> onTapSlot;
  final ValueChanged<RosterSlot> onLongPressSlot;
  final String? highlightedSlotLabel;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: sport == SportKind.baseball ? 0.92 : 1.0,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;

            return Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  painter: sport == SportKind.baseball
                      ? _BaseballDiamondPainter()
                      : _FootballTurfPainter(),
                ),
                // Stadium subtle vignette for legibility
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 0.95,
                      colors: [
                        Colors.transparent,
                        Colors.black.withAlpha(90),
                      ],
                    ),
                  ),
                ),
                // Positioned Player Medallions
                for (final slot in starters)
                  Positioned(
                    left: (slot.fieldX * width - 50).clamp(4.0, width - 104),
                    top: (slot.fieldY * height - 28).clamp(8.0, height - 62),
                    child: _FieldPlayerNode(
                      slot: slot,
                      highlighted: highlightedSlotLabel == slot.slotLabel,
                      onTap: () => onTapSlot(slot),
                      onLongPress: () => onLongPressSlot(slot),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FieldPlayerNode extends StatelessWidget {
  const _FieldPlayerNode({
    required this.slot,
    required this.highlighted,
    required this.onTap,
    required this.onLongPress,
  });

  final RosterSlot slot;
  final bool highlighted;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  String get _shortName {
    final parts = slot.playerName.split(' ');
    if (parts.length == 1) return parts.first;
    return parts.last == 'Jr.' && parts.length >= 3
        ? '${parts[parts.length - 2]} Jr.'
        : parts.last;
  }

  @override
  Widget build(BuildContext context) {
    final posColor = LegacyBrand.positionColor(slot.slotLabel);
    final posFg = LegacyBrand.positionForeground(slot.slotLabel);

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 100,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xEB0A0F1A),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: highlighted
                ? LegacyBrand.goldLight
                : LegacyBrand.gold.withAlpha(110),
            width: highlighted ? 1.8 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(110),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: posColor,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    slot.slotLabel,
                    style: LegacyTypography.display(10, color: posFg),
                  ),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      slot.livePts.toStringAsFixed(1),
                      style: LegacyTypography.stat(
                        12,
                        color: LegacyBrand.goldLight,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              _shortName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: LegacyBrand.onAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BaseballDiamondPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Mowed outfield grass stripes
    final bgPaint = Paint()..color = LegacyBrand.turfDark;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final stripePaint = Paint()..color = LegacyBrand.turfMid.withAlpha(170);
    const stripeCount = 10;
    final stripeW = size.width / stripeCount;
    for (var i = 0; i < stripeCount; i += 2) {
      canvas.drawRect(
        Rect.fromLTWH(i * stripeW, 0, stripeW, size.height),
        stripePaint,
      );
    }

    final home = Offset(size.width * 0.5, size.height * 0.86);
    final outfieldRadius = size.width * 0.78;

    // Warning track outer arc
    final trackPaint = Paint()
      ..color = LegacyBrand.infieldDirt.withAlpha(90)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18;
    canvas.drawArc(
      Rect.fromCircle(center: home, radius: outfieldRadius),
      -math.pi * 0.78,
      math.pi * 0.56,
      false,
      trackPaint,
    );

    // Infield dirt fan
    final infieldRadius = size.width * 0.39;
    final infieldPaint = Paint()..color = LegacyBrand.infieldDirt.withAlpha(195);
    canvas.drawArc(
      Rect.fromCircle(center: home, radius: infieldRadius),
      -math.pi * 0.76,
      math.pi * 0.52,
      true,
      infieldPaint,
    );

    // Inner infield grass diamond
    final baseDist = size.width * 0.25;
    final firstBase = Offset(home.dx + baseDist, home.dy - baseDist);
    final secondBase = Offset(home.dx, home.dy - baseDist * 2);
    final thirdBase = Offset(home.dx - baseDist, home.dy - baseDist);

    final grassDiamond = Path()
      ..moveTo(home.dx, home.dy - 24)
      ..lineTo(firstBase.dx - 16, firstBase.dy)
      ..lineTo(secondBase.dx, secondBase.dy + 16)
      ..lineTo(thirdBase.dx + 16, thirdBase.dy)
      ..close();
    canvas.drawPath(grassDiamond, Paint()..color = LegacyBrand.turfMid);

    // Chalk foul lines & basepaths
    final chalkPaint = Paint()
      ..color = LegacyBrand.chalk.withAlpha(165)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    canvas.drawLine(
      home,
      Offset(home.dx - size.width * 0.48, home.dy - size.width * 0.48),
      chalkPaint,
    );
    canvas.drawLine(
      home,
      Offset(home.dx + size.width * 0.48, home.dy - size.width * 0.48),
      chalkPaint,
    );

    final basePath = Path()
      ..moveTo(home.dx, home.dy)
      ..lineTo(firstBase.dx, firstBase.dy)
      ..lineTo(secondBase.dx, secondBase.dy)
      ..lineTo(thirdBase.dx, thirdBase.dy)
      ..close();
    canvas.drawPath(basePath, chalkPaint);

    // Pitcher's mound
    final mound = Offset(home.dx, home.dy - baseDist);
    canvas.drawCircle(
      mound,
      14,
      Paint()..color = LegacyBrand.infieldDirt.withAlpha(220),
    );
    canvas.drawRect(
      Rect.fromCenter(center: mound, width: 10, height: 3),
      Paint()..color = LegacyBrand.chalk,
    );

    // Bases
    final baseFill = Paint()..color = LegacyBrand.chalk;
    for (final pt in [firstBase, secondBase, thirdBase, home]) {
      canvas.save();
      canvas.translate(pt.dx, pt.dy);
      canvas.rotate(math.pi / 4);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: 8, height: 8),
        baseFill,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FootballTurfPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = LegacyBrand.turfDark);

    // Alternating 10-yard bands
    const bands = 8;
    final bandH = size.height / bands;
    final altPaint = Paint()..color = LegacyBrand.turfMid.withAlpha(160);
    for (var i = 0; i < bands; i += 2) {
      canvas.drawRect(Rect.fromLTWH(0, i * bandH, size.width, bandH), altPaint);
    }

    // Endzone header tint
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, bandH * 0.85),
      Paint()..color = LegacyBrand.navy.withAlpha(170),
    );

    // Yard lines & hash marks
    final chalk = Paint()
      ..color = LegacyBrand.chalk.withAlpha(135)
      ..strokeWidth = 1.4;
    for (var i = 1; i < bands; i++) {
      final y = i * bandH;
      canvas.drawLine(Offset(14, y), Offset(size.width - 14, y), chalk);
      // Hash marks
      for (final hx in [size.width * 0.36, size.width * 0.64]) {
        canvas.drawLine(
          Offset(hx - 4, y - bandH * 0.5),
          Offset(hx + 4, y - bandH * 0.5),
          chalk,
        );
      }
    }

    // Sidelines
    canvas.drawRect(
      Rect.fromLTWH(12, 6, size.width - 24, size.height - 12),
      Paint()
        ..color = LegacyBrand.chalk.withAlpha(150)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Line of scrimmage gold highlight
    final losY = size.height * 0.42;
    canvas.drawLine(
      Offset(12, losY),
      Offset(size.width - 12, losY),
      Paint()
        ..color = LegacyBrand.gold.withAlpha(190)
        ..strokeWidth = 2.2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
