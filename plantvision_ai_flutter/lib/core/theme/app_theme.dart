// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// PlantVision AI — Visual Polish V2: Vibrant Botanical Glassmorphism.
class AppTheme {
  // Core V2 palette
  static const Color background = Color(0xFFF4F2E8);
  static const Color mainCard = Color(0xFFFFFEF8);
  static const Color primaryGreen = Color(0xFF287447);
  static const Color brightLeafGreen = Color(0xFF65A968);
  static const Color darkForestText = Color(0xFF1E3829);
  static const Color primaryText = Color(0xFF1E3829);
  static const Color secondaryText = Color(0xFF657568);
  static const Color highlight = Color(0xFFD7EB9B);
  static const Color secondaryAccent = Color(0xFFE8957D);
  static const Color white = Color(0xFFFFFFFF);

  // Supporting natural surfaces & accessible semantic colors
  static const Color primarySurface = mainCard;
  static const Color secondarySurface = Color(0xFFEAE7D6);
  static const Color cardBorder = Color(0xFFD6DEC9);
  static const Color mutedOlive = brightLeafGreen;
  static const Color darkForestGreen = darkForestText;
  static const Color warning = Color(0xFFC46D48);
  static const Color error = Color(0xFFB53D34);

  // Shared aliases kept so existing screens inherit V2 automatically
  static const Color backgroundDeep = Color(0xFFE6E8D8);
  static const Color glassSurface = mainCard;
  static const Color emerald = primaryGreen;
  static const Color emeraldDeep = darkForestText;
  static const Color mint = primaryGreen;
  static const Color primary = primaryGreen;
  static const Color darkGreen = darkForestText;
  static const Color surface = mainCard;
  static const Color accent = highlight;
  static const Color forestPrimary = darkForestText;
  static const Color leafAccent = brightLeafGreen;
  static const Color sproutSoft = highlight;
  static const Color parchment = mainCard;
  static const Color nightCanopy = darkForestText;
  static const Color nightSurface = secondarySurface;
  static const Color warningAmber = warning;
  static const Color criticalCoral = error;
  static const Color infoSlate = secondaryText;

  static const double cardRadius = 22;
  static const double buttonRadius = 18;
  static const double navRadius = 28;

  /// Unified Vibrant Botanical Glassmorphism theme for Android & Web.
  static ThemeData light() => _buildVibrantBotanical();
  static ThemeData dark() => _buildVibrantBotanical();

  static ThemeData _buildVibrantBotanical() {
    const scheme = ColorScheme.light(
      primary: primaryGreen,
      onPrimary: white,
      primaryContainer: Color(0xFFDCEBDB),
      onPrimaryContainer: darkForestText,
      secondary: brightLeafGreen,
      onSecondary: white,
      secondaryContainer: secondarySurface,
      onSecondaryContainer: darkForestText,
      tertiary: secondaryAccent,
      onTertiary: darkForestText,
      surface: background,
      onSurface: darkForestText,
      onSurfaceVariant: secondaryText,
      surfaceContainerLowest: white,
      surfaceContainerLow: mainCard,
      surfaceContainer: Color(0xFFF0EFE3),
      surfaceContainerHigh: secondarySurface,
      surfaceContainerHighest: Color(0xFFDFDEC8),
      error: error,
      onError: white,
      errorContainer: Color(0xFFF9E2DC),
      onErrorContainer: Color(0xFF6B2019),
      outline: cardBorder,
      outlineVariant: Color(0xFFE2E5D8),
    );

    final baseText = ThemeData.light().textTheme;
    final body = GoogleFonts.plusJakartaSansTextTheme(baseText).apply(
      bodyColor: darkForestText,
      displayColor: darkForestText,
    );
    final display = GoogleFonts.frauncesTextTheme(baseText).apply(
      bodyColor: darkForestText,
      displayColor: darkForestText,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      dividerColor: darkForestText.withValues(alpha: 0.09),
      textTheme: body.copyWith(
        displaySmall: display.displaySmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: darkForestText,
          letterSpacing: -0.5,
        ),
        headlineMedium: display.headlineMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: darkForestText,
          letterSpacing: -0.3,
        ),
        headlineSmall: display.headlineSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: darkForestText,
        ),
        titleLarge: display.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: darkForestText,
        ),
        titleMedium: body.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: darkForestText,
        ),
        titleSmall: body.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: darkForestText,
        ),
        bodyMedium: body.bodyMedium?.copyWith(color: darkForestText),
        bodySmall: body.bodySmall?.copyWith(color: secondaryText),
        labelLarge: body.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: darkForestText,
        ),
        labelMedium: body.labelMedium?.copyWith(color: secondaryText),
        labelSmall: body.labelSmall?.copyWith(color: secondaryText),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: darkForestText,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: mainCard.withValues(alpha: 0.92),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: cardBorder, width: 1.1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: white,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          textStyle: body.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: darkForestText,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          side: BorderSide(color: primaryGreen.withValues(alpha: 0.45)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryGreen,
          minimumSize: const Size(44, 44),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: highlight.withValues(alpha: 0.48),
        side: BorderSide(color: primaryGreen.withValues(alpha: 0.20)),
        labelStyle: body.labelSmall?.copyWith(
          color: darkForestText,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? white
              : darkForestText.withValues(alpha: 0.60),
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? primaryGreen
              : secondarySurface,
        ),
        trackOutlineColor: WidgetStatePropertyAll(cardBorder),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.selected) ? primaryGreen : mainCard,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.selected) ? white : darkForestText,
          ),
          side: WidgetStatePropertyAll(
            BorderSide(color: cardBorder),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: darkForestText,
        contentTextStyle: body.bodyMedium?.copyWith(color: mainCard),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: mainCard,
        modalBackgroundColor: mainCard,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          side: const BorderSide(color: cardBorder),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: mainCard,
        titleTextStyle: display.titleLarge?.copyWith(color: darkForestText),
        contentTextStyle: body.bodyMedium?.copyWith(color: secondaryText),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: cardBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: mainCard.withValues(alpha: 0.94),
        hintStyle: body.bodyMedium?.copyWith(
          color: secondaryText.withValues(alpha: 0.85),
        ),
        prefixIconColor: primaryGreen,
        suffixIconColor: secondaryText,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: primaryGreen, width: 1.6),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primaryGreen,
        linearTrackColor: highlight.withValues(alpha: 0.45),
      ),
    );
  }
}
