import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:legacy_native_prototype/models/domain_models.dart';
import 'package:legacy_native_prototype/theme/legacy_tokens.dart';

/// Touch-scrubbable Impeller `CustomPainter` Career Arc chart.
/// Dragging horizontally across seasons snaps to the nearest season with
/// haptic selection clicks and displays the exact fantasy point readout.
class CareerArcChart extends StatefulWidget {
  const CareerArcChart({
    required this.points,
    this.height = 156,
    super.key,
  });

  final List<CareerSeasonPoint> points;
  final double height;

  @override
  State<CareerArcChart> createState() => _CareerArcChartState();
}

class _CareerArcChartState extends State<CareerArcChart> {
  int? _scrubIndex;

  void _updateScrub(double localX, double width) {
    if (widget.points.isEmpty) return;
    const padX = 16.0;
    final usable = math.max(1.0, width - padX * 2);
    final ratio = ((localX - padX) / usable).clamp(0.0, 1.0);
    final idx = (ratio * (widget.points.length - 1)).round();
    if (idx != _scrubIndex) {
      setState(() => _scrubIndex = idx);
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    if (widget.points.isEmpty) return const SizedBox.shrink();

    final peak = widget.points.reduce(
      (a, b) => a.fantasyPoints >= b.fantasyPoints ? a : b,
    );
    final activePoint =
        _scrubIndex != null ? widget.points[_scrubIndex!] : peak;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _scrubIndex != null
                  ? 'SEASON ${activePoint.year}'
                  : 'PEAK SEASON (${peak.year})',
              style: LegacyTypography.display(
                12,
                color: palette.fg3,
                letterSpacing: 1.0,
              ),
            ),
            Text(
              '${activePoint.fantasyPoints.round()} FPTS',
              style: LegacyTypography.stat(15, color: palette.goldText),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: (d) =>
                  _updateScrub(d.localPosition.dx, constraints.maxWidth),
              onHorizontalDragUpdate: (d) =>
                  _updateScrub(d.localPosition.dx, constraints.maxWidth),
              onTapDown: (d) =>
                  _updateScrub(d.localPosition.dx, constraints.maxWidth),
              child: SizedBox(
                height: widget.height,
                width: constraints.maxWidth,
                child: CustomPaint(
                  painter: _CareerArcPainter(
                    points: widget.points,
                    activeIndex: _scrubIndex,
                    lineColor: LegacyBrand.gold,
                    gridColor: palette.outlineSubtle,
                    labelColor: palette.fg4,
                    nodeFill: LegacyBrand.navy,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 4),
        Text(
          'Drag across chart to inspect seasons',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: palette.fg4),
        ),
      ],
    );
  }
}

class _CareerArcPainter extends CustomPainter {
  _CareerArcPainter({
    required this.points,
    required this.activeIndex,
    required this.lineColor,
    required this.gridColor,
    required this.labelColor,
    required this.nodeFill,
  });

  final List<CareerSeasonPoint> points;
  final int? activeIndex;
  final Color lineColor;
  final Color gridColor;
  final Color labelColor;
  final Color nodeFill;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const padX = 16.0;
    const padTop = 14.0;
    const padBottom = 26.0;
    final chartHeight = size.height - padTop - padBottom;
    final chartWidth = size.width - padX * 2;

    final maxVal =
        points.map((e) => e.fantasyPoints).reduce(math.max) * 1.08;
    final minVal =
        points.map((e) => e.fantasyPoints).reduce(math.min) * 0.72;
    final span = math.max(1.0, maxVal - minVal);

    // Subtle horizontal guide lines
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i <= 2; i++) {
      final y = padTop + (chartHeight / 2) * i;
      canvas.drawLine(Offset(padX, y), Offset(size.width - padX, y), gridPaint);
    }

    final offsets = <Offset>[];
    for (var i = 0; i < points.length; i++) {
      final t = points.length == 1 ? 0.5 : i / (points.length - 1);
      final x = padX + t * chartWidth;
      final norm = (points[i].fantasyPoints - minVal) / span;
      final y = padTop + chartHeight * (1 - norm);
      offsets.add(Offset(x, y));
    }

    // Smooth cubic curve path
    final linePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
    for (var i = 0; i < offsets.length - 1; i++) {
      final p0 = offsets[i];
      final p1 = offsets[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final areaPath = Path.from(linePath)
      ..lineTo(offsets.last.dx, padTop + chartHeight)
      ..lineTo(offsets.first.dx, padTop + chartHeight)
      ..close();

    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withAlpha(90),
          lineColor.withAlpha(0),
        ],
      ).createShader(Rect.fromLTWH(0, padTop, size.width, chartHeight));
    canvas.drawPath(areaPath, areaPaint);

    final strokePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(linePath, strokePaint);

    // Active scrub vertical guide
    if (activeIndex != null && activeIndex! < offsets.length) {
      final activePt = offsets[activeIndex!];
      final scrubPaint = Paint()
        ..color = lineColor.withAlpha(140)
        ..strokeWidth = 1.2;
      canvas.drawLine(
        Offset(activePt.dx, padTop),
        Offset(activePt.dx, padTop + chartHeight),
        scrubPaint,
      );
    }

    // Nodes & Year labels
    for (var i = 0; i < offsets.length; i++) {
      final pt = offsets[i];
      final isSelected = activeIndex == i;
      canvas.drawCircle(
        pt,
        isSelected ? 6.0 : 3.8,
        Paint()..color = isSelected ? lineColor : nodeFill,
      );
      canvas.drawCircle(
        pt,
        isSelected ? 6.0 : 3.8,
        Paint()
          ..color = isSelected ? LegacyBrand.onAccent : lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: points[i].year,
          style: TextStyle(
            color: isSelected ? lineColor : labelColor,
            fontSize: 10.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            fontFeatures: LegacyTypography.tabular,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(pt.dx - tp.width / 2, padTop + chartHeight + 7),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CareerArcPainter oldDelegate) {
    return oldDelegate.activeIndex != activeIndex ||
        oldDelegate.points != points ||
        oldDelegate.gridColor != gridColor;
  }
}
