import 'package:material_ui/material_ui.dart';

/// Design tokens ported directly from `lib/design-tokens/src/lib/colors.ts`
/// and `docs/design/brand.md` (signature Dark default + WCAG AA Light theme).
abstract final class LegacyBrand {
  static const Color navy = Color(0xFF1B3A5C);
  static const Color navyLight = Color(0xFF2C4A7C);
  static const Color navyDark = Color(0xFF143050);

  static const Color seamRed = Color(0xFFC41E3A);
  static const Color seamRedLight = Color(0xFFE63950);
  static const Color seamRedDark = Color(0xFF8B1A2B);

  static const Color gold = Color(0xFFC5A55A);
  static const Color goldLight = Color(0xFFD4BB78);
  static const Color goldDark = Color(0xFFA68B3E);
  static const Color goldLightFill = Color(0xFFB8942B);
  static const Color goldLightText = Color(0xFF7A6220);

  static const Color fieldGreen = Color(0xFF2D6A4F);
  static const Color turfDark = Color(0xFF153829);
  static const Color turfMid = Color(0xFF1E4D38);
  static const Color infieldDirt = Color(0xFF6B4F35);
  static const Color chalk = Color(0xFFE8EEF5);

  static const Color onAccent = Color(0xFFF8FAFC);
  static const Color onGold = Color(0xFF0B1220);

  /// Authoritative per-position palette from `lib/design-tokens/src/lib/colors.ts`.
  static const Map<String, Color> positionColors = {
    // Baseball
    'P': Color(0xFF7B5EA7),
    'SP': Color(0xFF7B5EA7),
    'RP': Color(0xFF2E7D6E),
    'C': Color(0xFFC41E3A),
    '1B': Color(0xFFB5651D),
    '2B': Color(0xFFC5A55A),
    '3B': Color(0xFF2D6A4F),
    'SS': Color(0xFF2C4A7C),
    'OF': Color(0xFF64748B),
    'LF': Color(0xFF64748B),
    'CF': Color(0xFF64748B),
    'RF': Color(0xFF64748B),
    'DH': Color(0xFF8B2635),
    // Football
    'QB': Color(0xFFC41E3A),
    'RB': Color(0xFF8B6F47),
    'WR': Color(0xFF2D6A4F),
    'TE': Color(0xFF7C8794),
    'FLEX': Color(0xFFC49A6C),
    'K': Color(0xFFC5A55A),
    'DST': Color(0xFFC41E3A),
    'DL': Color(0xFFC25A2A),
    'LB': Color(0xFF9B7A3D),
    'DB': Color(0xFF1B3A5C),
  };

  static Color positionColor(String pos) => positionColors[pos] ?? gold;

  static Color positionForeground(String pos) {
    if (pos == '2B' || pos == 'K' || pos == 'FLEX') return onGold;
    return onAccent;
  }
}

class LegacyPalette extends ThemeExtension<LegacyPalette> {
  const LegacyPalette({
    required this.bg,
    required this.surfaceSubtle,
    required this.surfacePanel,
    required this.surfaceCard,
    required this.surfaceRaised,
    required this.border,
    required this.outlineSubtle,
    required this.fg1,
    required this.fgStrong,
    required this.fg2,
    required this.fg3,
    required this.fg4,
    required this.goldText,
    required this.successFg,
    required this.successSoft,
    required this.dangerFg,
    required this.dangerSoft,
    required this.warningFg,
    required this.warningSoft,
    required this.infoFg,
    required this.infoSoft,
    required this.glassBg,
  });

  final Color bg;
  final Color surfaceSubtle;
  final Color surfacePanel;
  final Color surfaceCard;
  final Color surfaceRaised;
  final Color border;
  final Color outlineSubtle;
  final Color fg1;
  final Color fgStrong;
  final Color fg2;
  final Color fg3;
  final Color fg4;
  final Color goldText;
  final Color successFg;
  final Color successSoft;
  final Color dangerFg;
  final Color dangerSoft;
  final Color warningFg;
  final Color warningSoft;
  final Color infoFg;
  final Color infoSoft;
  final Color glassBg;

  static const LegacyPalette dark = LegacyPalette(
    bg: Color(0xFF0A0F1A),
    surfaceSubtle: Color(0xFF0D1526),
    surfacePanel: Color(0xFF111B2F),
    surfaceCard: Color(0xFF16223A),
    surfaceRaised: Color(0xFF1C2A47),
    border: Color(0xFF1F2D48),
    outlineSubtle: Color(0xFF1C2740),
    fg1: Color(0xFFF8FAFC),
    fgStrong: Color(0xFFFFFFFF),
    fg2: Color(0xFFDEE6FF),
    fg3: Color(0xFF9CAAC5),
    fg4: Color(0xFF8296CA),
    goldText: LegacyBrand.goldLight,
    successFg: Color(0xFF6FD39A),
    successSoft: Color(0x38226E4A),
    dangerFg: Color(0xFFE07A8C),
    dangerSoft: Color(0x38B02E44),
    warningFg: Color(0xFFE3B870),
    warningSoft: Color(0x38B07626),
    infoFg: Color(0xFF8FB4E8),
    infoSoft: Color(0x38466EB0),
    glassBg: Color(0xDD0A0F1A),
  );

  static const LegacyPalette light = LegacyPalette(
    bg: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFEDF1F7),
    surfacePanel: Color(0xFFEFF4FB),
    surfaceCard: Color(0xFFF5F7FA),
    surfaceRaised: Color(0xFFFFFFFF),
    border: Color(0xFFD0DAE8),
    outlineSubtle: Color(0xFFE1E7F0),
    fg1: Color(0xFF0B1220),
    fgStrong: Color(0xFF000000),
    fg2: Color(0xFF1F2937),
    fg3: Color(0xFF4A6080),
    fg4: Color(0xFF606D85),
    goldText: LegacyBrand.goldLightText,
    successFg: Color(0xFF1B6141),
    successSoft: Color(0x1F226E4A),
    dangerFg: Color(0xFFA8203A),
    dangerSoft: Color(0x1AB02E44),
    warningFg: Color(0xFF7F5210),
    warningSoft: Color(0x24B07626),
    infoFg: Color(0xFF2B5A9C),
    infoSoft: Color(0x1F466EB0),
    glassBg: Color(0xE6FFFFFF),
  );

  @override
  LegacyPalette copyWith({
    Color? bg,
    Color? surfaceSubtle,
    Color? surfacePanel,
    Color? surfaceCard,
    Color? surfaceRaised,
    Color? border,
    Color? outlineSubtle,
    Color? fg1,
    Color? fgStrong,
    Color? fg2,
    Color? fg3,
    Color? fg4,
    Color? goldText,
    Color? successFg,
    Color? successSoft,
    Color? dangerFg,
    Color? dangerSoft,
    Color? warningFg,
    Color? warningSoft,
    Color? infoFg,
    Color? infoSoft,
    Color? glassBg,
  }) {
    return LegacyPalette(
      bg: bg ?? this.bg,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      surfacePanel: surfacePanel ?? this.surfacePanel,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      border: border ?? this.border,
      outlineSubtle: outlineSubtle ?? this.outlineSubtle,
      fg1: fg1 ?? this.fg1,
      fgStrong: fgStrong ?? this.fgStrong,
      fg2: fg2 ?? this.fg2,
      fg3: fg3 ?? this.fg3,
      fg4: fg4 ?? this.fg4,
      goldText: goldText ?? this.goldText,
      successFg: successFg ?? this.successFg,
      successSoft: successSoft ?? this.successSoft,
      dangerFg: dangerFg ?? this.dangerFg,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      warningFg: warningFg ?? this.warningFg,
      warningSoft: warningSoft ?? this.warningSoft,
      infoFg: infoFg ?? this.infoFg,
      infoSoft: infoSoft ?? this.infoSoft,
      glassBg: glassBg ?? this.glassBg,
    );
  }

  @override
  LegacyPalette lerp(ThemeExtension<LegacyPalette>? other, double t) {
    if (other is! LegacyPalette) return this;
    return LegacyPalette(
      bg: Color.lerp(bg, other.bg, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      surfacePanel: Color.lerp(surfacePanel, other.surfacePanel, t)!,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      border: Color.lerp(border, other.border, t)!,
      outlineSubtle: Color.lerp(outlineSubtle, other.outlineSubtle, t)!,
      fg1: Color.lerp(fg1, other.fg1, t)!,
      fgStrong: Color.lerp(fgStrong, other.fgStrong, t)!,
      fg2: Color.lerp(fg2, other.fg2, t)!,
      fg3: Color.lerp(fg3, other.fg3, t)!,
      fg4: Color.lerp(fg4, other.fg4, t)!,
      goldText: Color.lerp(goldText, other.goldText, t)!,
      successFg: Color.lerp(successFg, other.successFg, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      dangerFg: Color.lerp(dangerFg, other.dangerFg, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      warningFg: Color.lerp(warningFg, other.warningFg, t)!,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t)!,
      infoFg: Color.lerp(infoFg, other.infoFg, t)!,
      infoSoft: Color.lerp(infoSoft, other.infoSoft, t)!,
      glassBg: Color.lerp(glassBg, other.glassBg, t)!,
    );
  }
}

extension LegacyThemeContext on BuildContext {
  LegacyPalette get palette =>
      Theme.of(this).extension<LegacyPalette>() ?? LegacyPalette.dark;
}

abstract final class LegacyTypography {
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static TextStyle display(
    double size, {
    Color? color,
    FontWeight weight = FontWeight.w800,
    double letterSpacing = 0.8,
  }) {
    return TextStyle(
      fontSize: size,
      fontWeight: weight,
      letterSpacing: letterSpacing,
      height: 1.05,
      color: color,
      fontFeatures: tabular,
    );
  }

  static TextStyle editorial(
    double size, {
    Color? color,
    FontStyle style = FontStyle.normal,
  }) {
    return TextStyle(
      fontFamily: 'Georgia',
      fontSize: size,
      height: 1.45,
      fontStyle: style,
      color: color,
    );
  }

  static TextStyle stat(
    double size, {
    Color? color,
    FontWeight weight = FontWeight.w800,
  }) {
    return TextStyle(
      fontSize: size,
      fontWeight: weight,
      letterSpacing: 0.2,
      color: color,
      fontFeatures: tabular,
    );
  }
}

ThemeData buildLegacyTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final palette = isDark ? LegacyPalette.dark : LegacyPalette.light;

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: palette.bg,
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: LegacyBrand.navy,
      onPrimary: LegacyBrand.onAccent,
      secondary: isDark ? LegacyBrand.gold : LegacyBrand.goldLightFill,
      onSecondary: LegacyBrand.onGold,
      error: LegacyBrand.seamRed,
      onError: LegacyBrand.onAccent,
      surface: palette.surfacePanel,
      onSurface: palette.fg1,
    ),
    dividerColor: palette.outlineSubtle,
    extensions: [palette],
  );
}
