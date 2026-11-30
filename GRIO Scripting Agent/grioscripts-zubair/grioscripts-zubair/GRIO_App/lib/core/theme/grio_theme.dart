import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'grio_colors.dart';

/// Consistent spacing scale tokens across mobile, tablet, and desktop.
class GrioSpacing {
  GrioSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Responsive layout breakpoints matching Material 3 adaptive guidelines.
class GrioBreakpoints {
  GrioBreakpoints._();

  static const double tablet = 600;
  static const double wideStudio = 900;
  static const double desktop = 1100;
  static const double maxContentWidth = 1200;
}

/// Material Design 3 theme configuration preserving GRIO's Apple-Grade Dark UI
/// with a high-contrast Light Mode counterpart.
class GrioTheme {
  GrioTheme._();

  static const double cardRadius = 14;
  static const double buttonRadius = 10;
  static const double inputRadius = 10;
  static const double chipRadius = 8;
  static const double pillRadius = 9999;

  static ThemeData get darkTheme => _buildTheme(
        brightness: Brightness.dark,
        tokens: GrioThemeTokens.dark,
      );

  static ThemeData get lightTheme => _buildTheme(
        brightness: Brightness.light,
        tokens: GrioThemeTokens.light,
      );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required GrioThemeTokens tokens,
  }) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: tokens.accentBlue,
      onPrimary: Colors.white,
      primaryContainer: tokens.accentBlueSubtle,
      onPrimaryContainer: tokens.accentBlue,
      secondary: tokens.accentBlueHover,
      onSecondary: Colors.white,
      secondaryContainer: tokens.elevated,
      onSecondaryContainer: tokens.textPrimary,
      tertiary: GrioColors.statusSuccess,
      onTertiary: Colors.white,
      error: GrioColors.statusDanger,
      onError: Colors.white,
      surface: tokens.surface,
      onSurface: tokens.textPrimary,
      onSurfaceVariant: tokens.textSecondary,
      surfaceContainerLowest: tokens.canvas,
      surfaceContainerLow: tokens.surface,
      surfaceContainer: tokens.surface,
      surfaceContainerHigh: tokens.elevated,
      surfaceContainerHighest: tokens.elevated,
      outline: tokens.borderSubtle,
      outlineVariant: tokens.borderHover,
    );

    final baseTextTheme = TextTheme(
      displaySmall: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.7,
        height: 1.15,
        color: tokens.textPrimary,
      ),
      headlineLarge: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.2,
        color: tokens.textPrimary,
      ),
      headlineMedium: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        height: 1.25,
        color: tokens.textPrimary,
      ),
      headlineSmall: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        color: tokens.textPrimary,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: tokens.textPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: tokens.textPrimary,
      ),
      titleSmall: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: tokens.textPrimary,
      ),
      bodyLarge: TextStyle(
        fontSize: 14,
        height: 1.5,
        color: tokens.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 13,
        height: 1.45,
        color: tokens.textSecondary,
      ),
      bodySmall: TextStyle(
        fontSize: 11.5,
        height: 1.4,
        color: tokens.textTertiary,
      ),
      labelLarge: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: tokens.textPrimary,
      ),
      labelMedium: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        color: tokens.textSecondary,
      ),
      labelSmall: TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: tokens.textTertiary,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: tokens.canvas,
      canvasColor: tokens.canvas,
      extensions: [tokens],
      fontFamily: 'Inter',
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.surface,
        foregroundColor: tokens.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        shape: Border(bottom: BorderSide(color: tokens.borderSubtle, width: 1)),
      ),
      cardTheme: CardThemeData(
        color: tokens.surface,
        elevation: isDark ? 0 : 0.5,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: BorderSide(color: tokens.borderSubtle, width: 1),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: tokens.elevated,
        selectedColor: tokens.accentBlueSubtle,
        side: BorderSide(color: tokens.borderSubtle),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(chipRadius),
        ),
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: tokens.textPrimary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.elevated.withValues(alpha: isDark ? 0.75 : 0.95),
        hintStyle: TextStyle(color: tokens.textTertiary, fontSize: 13),
        labelStyle: TextStyle(color: tokens.textSecondary, fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: GrioSpacing.md + 2,
          vertical: GrioSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(inputRadius),
          borderSide: BorderSide(color: tokens.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(inputRadius),
          borderSide: BorderSide(color: tokens.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(inputRadius),
          borderSide: BorderSide(color: tokens.accentBlue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(inputRadius),
          borderSide: const BorderSide(color: GrioColors.statusDanger),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: tokens.accentBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: tokens.accentBlue,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tokens.textPrimary,
          backgroundColor: tokens.elevated,
          minimumSize: const Size(0, 42),
          side: BorderSide(color: tokens.borderSubtle),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: tokens.accentBlue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(chipRadius),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: tokens.borderSubtle,
        thickness: 1,
        space: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.surface,
        indicatorColor: tokens.accentBlueSubtle,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? tokens.accentBlue : tokens.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: isSelected ? tokens.accentBlue : tokens.textSecondary,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: tokens.surface,
        indicatorColor: tokens.accentBlueSubtle,
        selectedIconTheme: IconThemeData(color: tokens.accentBlue, size: 22),
        unselectedIconTheme:
            IconThemeData(color: tokens.textSecondary, size: 22),
        selectedLabelTextStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: tokens.accentBlue,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: tokens.textSecondary,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.elevated,
        contentTextStyle: TextStyle(color: tokens.textPrimary, fontSize: 13),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(buttonRadius),
          side: BorderSide(color: tokens.borderHover),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.elevated,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: BorderSide(color: tokens.borderHover),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.elevated,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
          side: BorderSide(color: tokens.borderHover),
        ),
      ),
      textTheme: baseTextTheme,
    );
  }
}
