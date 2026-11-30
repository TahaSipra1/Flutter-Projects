import 'package:flutter/material.dart';

/// Apple-Grade Dark & Light UI Design Tokens from DESIGN.md and tailwind.config.ts.
class GrioColors {
  GrioColors._();

  // Dark Mode Core Tokens (Default)
  static const Color canvasDark = Color(0xFF121212);
  static const Color surfaceDark = Color(0xFF1C1C1C);
  static const Color elevatedDark = Color(0xFF242424);
  static const Color borderSubtleDark = Color(0xFF303031);
  static const Color borderHoverDark = Color(0xFF454546);
  static const Color textPrimaryDark = Color(0xFFF5F5F7);
  static const Color textSecondaryDark = Color(0xFF86868B);
  static const Color textTertiaryDark = Color(0xFF515154);
  static const Color accentBlueDark = Color(0xFF1D8CD8);
  static const Color accentBlueHoverDark = Color(0xFF1877B8);
  static const Color accentBlueSubtleDark = Color(0x261D8CD8);

  // Light Mode Core Tokens (DESIGN.md)
  static const Color canvasLight = Color(0xFFF5F5F7);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color elevatedLight = Color(0xFFFFFFFF);
  static const Color borderSubtleLight = Color(0xFFE5E5EA);
  static const Color borderHoverLight = Color(0xFFD1D1D6);
  static const Color textPrimaryLight = Color(0xFF1D1D1F);
  static const Color textSecondaryLight = Color(0xFF86868B);
  static const Color textTertiaryLight = Color(0xFF8E8E93);
  static const Color accentBlueLight = Color(0xFF0071E3);
  static const Color accentBlueHoverLight = Color(0xFF0077ED);
  static const Color accentBlueSubtleLight = Color(0x1A0071E3);

  // Shared Status Accents
  static const Color statusSuccess = Color(0xFF30D158);
  static const Color statusWarning = Color(0xFFFFD60A);
  static const Color statusDanger = Color(0xFFFF453A);

  // 14 Platform Brand Colors (from types.ts & tailwind.config.ts)
  static const Color reddit = Color(0xFFFF4500);
  static const Color xTwitter = Color(0xFFFFFFFF);
  static const Color youtube = Color(0xFFFF0000);
  static const Color tiktok = Color(0xFF00F2FE);
  static const Color instagram = Color(0xFFE1306C);
  static const Color hackerNews = Color(0xFFFF6600);
  static const Color indieHackers = Color(0xFF4E88B4);
  static const Color linkedin = Color(0xFF0A66C2);
  static const Color quora = Color(0xFFB92B27);
  static const Color productHunt = Color(0xFFDA552F);
  static const Color betalist = Color(0xFF86868B);
  static const Color medium = Color(0xFF00AB6C);
  static const Color threads = Color(0xFFFFFFFF);
  static const Color facebook = Color(0xFF1877F2);

  /// Ensures pure-white brand tints remain high-contrast in Light Mode.
  static Color adaptiveBrandColor(Color color, Brightness brightness) {
    if (brightness == Brightness.light && color.toARGB32() == 0xFFFFFFFF) {
      return textPrimaryLight;
    }
    return color;
  }
}

/// ThemeExtension exposing semantic GRIO tokens cleanly across dark/light modes.
class GrioThemeTokens extends ThemeExtension<GrioThemeTokens> {
  const GrioThemeTokens({
    required this.canvas,
    required this.surface,
    required this.elevated,
    required this.borderSubtle,
    required this.borderHover,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.accentBlue,
    required this.accentBlueHover,
    required this.accentBlueSubtle,
  });

  final Color canvas;
  final Color surface;
  final Color elevated;
  final Color borderSubtle;
  final Color borderHover;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color accentBlue;
  final Color accentBlueHover;
  final Color accentBlueSubtle;

  static const GrioThemeTokens dark = GrioThemeTokens(
    canvas: GrioColors.canvasDark,
    surface: GrioColors.surfaceDark,
    elevated: GrioColors.elevatedDark,
    borderSubtle: GrioColors.borderSubtleDark,
    borderHover: GrioColors.borderHoverDark,
    textPrimary: GrioColors.textPrimaryDark,
    textSecondary: GrioColors.textSecondaryDark,
    textTertiary: GrioColors.textTertiaryDark,
    accentBlue: GrioColors.accentBlueDark,
    accentBlueHover: GrioColors.accentBlueHoverDark,
    accentBlueSubtle: GrioColors.accentBlueSubtleDark,
  );

  static const GrioThemeTokens light = GrioThemeTokens(
    canvas: GrioColors.canvasLight,
    surface: GrioColors.surfaceLight,
    elevated: GrioColors.elevatedLight,
    borderSubtle: GrioColors.borderSubtleLight,
    borderHover: GrioColors.borderHoverLight,
    textPrimary: GrioColors.textPrimaryLight,
    textSecondary: GrioColors.textSecondaryLight,
    textTertiary: GrioColors.textTertiaryLight,
    accentBlue: GrioColors.accentBlueLight,
    accentBlueHover: GrioColors.accentBlueHoverLight,
    accentBlueSubtle: GrioColors.accentBlueSubtleLight,
  );

  @override
  GrioThemeTokens copyWith({
    Color? canvas,
    Color? surface,
    Color? elevated,
    Color? borderSubtle,
    Color? borderHover,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? accentBlue,
    Color? accentBlueHover,
    Color? accentBlueSubtle,
  }) {
    return GrioThemeTokens(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      elevated: elevated ?? this.elevated,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderHover: borderHover ?? this.borderHover,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      accentBlue: accentBlue ?? this.accentBlue,
      accentBlueHover: accentBlueHover ?? this.accentBlueHover,
      accentBlueSubtle: accentBlueSubtle ?? this.accentBlueSubtle,
    );
  }

  @override
  GrioThemeTokens lerp(ThemeExtension<GrioThemeTokens>? other, double t) {
    if (other is! GrioThemeTokens) return this;
    return GrioThemeTokens(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      elevated: Color.lerp(elevated, other.elevated, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderHover: Color.lerp(borderHover, other.borderHover, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      accentBlue: Color.lerp(accentBlue, other.accentBlue, t)!,
      accentBlueHover: Color.lerp(accentBlueHover, other.accentBlueHover, t)!,
      accentBlueSubtle: Color.lerp(accentBlueSubtle, other.accentBlueSubtle, t)!,
    );
  }
}

extension GrioThemeContextX on BuildContext {
  GrioThemeTokens get grio =>
      Theme.of(this).extension<GrioThemeTokens>() ?? GrioThemeTokens.dark;
}
