import 'package:material_ui/material_ui.dart';
import 'package:legacy_native_prototype/theme/legacy_tokens.dart';

class PositionBadge extends StatelessWidget {
  const PositionBadge({
    required this.position,
    this.compact = false,
    super.key,
  });

  final String position;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final bg = LegacyBrand.positionColor(position);
    final fg = LegacyBrand.positionForeground(position);

    return Container(
      constraints: BoxConstraints(minWidth: compact ? 28 : 34),
      height: compact ? 20 : 24,
      padding: EdgeInsets.symmetric(horizontal: compact ? 5 : 7),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(compact ? 6 : 7),
      ),
      child: Text(
        position,
        style: LegacyTypography.display(
          compact ? 11 : 12,
          color: fg,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
