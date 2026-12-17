import 'package:flutter/material.dart';

class AqariColors {
  AqariColors._();

  // Core Surfaces (Identity.md & Stitch Tailwind tokens)
  static const Color surface = Color(0xFFFBF9F5);
  static const Color surfaceDim = Color(0xFFDBDAD6);
  static const Color surfaceBright = Color(0xFFFBF9F5);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF5F3EF);
  static const Color surfaceContainer = Color(0xFFEFEEEA);
  static const Color surfaceContainerHigh = Color(0xFFEAE8E4);
  static const Color surfaceContainerHighest = Color(0xFFE4E2DE);
  static const Color surfaceVariant = Color(0xFFE4E2DE);
  static const Color background = Color(0xFFFBF9F5);

  // Text & Borders
  static const Color onSurface = Color(0xFF1B1C1A);
  static const Color onSurfaceVariant = Color(0xFF44474D);
  static const Color charcoal = Color(0xFF1A1A1A);
  static const Color slateCustom = Color(0xFF64748B);
  static const Color outline = Color(0xFF75777E);
  static const Color outlineVariant = Color(0xFFC5C6CE);
  static const Color surfaceTint = Color(0xFF505F7B);

  // Brand Primary (Deep Nile Navy)
  static const Color primary = Color(0xFF000616);
  static const Color primaryContainer = Color(0xFF0F1F38);
  static const Color navyLight = Color(0xFF1B2E4D);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryContainer = Color(0xFF7887A5);
  static const Color primaryFixed = Color(0xFFD6E3FF);
  static const Color primaryFixedDim = Color(0xFFB8C7E7);
  static const Color onPrimaryFixed = Color(0xFF0B1C34);

  // Brand Secondary (Champagne Gold)
  static const Color secondary = Color(0xFF725B38);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFFEDEB2);
  static const Color onSecondaryContainer = Color(0xFF78603E);
  static const Color secondaryFixed = Color(0xFFFEDEB2);
  static const Color secondaryFixedDim = Color(0xFFE0C298);
  static const Color onSecondaryFixed = Color(0xFF281800);
  static const Color onSecondaryFixedVariant = Color(0xFF584423);
  static const Color gold = Color(0xFFC5A880);
  static const Color goldLight = Color(0xFFDFCCA8);
  static const Color goldDark = Color(0xFF9E8056);

  // Tertiary / Success
  static const Color tertiary = Color(0xFF000904);
  static const Color tertiaryContainer = Color(0xFF002516);
  static const Color onTertiaryContainer = Color(0xFF009A6A);
  static const Color tertiaryFixed = Color(0xFF6FFBBE);
  static const Color tertiaryFixedDim = Color(0xFF4EDEA3);
  static const Color onTertiaryFixed = Color(0xFF002114);
  static const Color emeraldBg = Color(0xFFECFDF5);
  static const Color emeraldText = Color(0xFF059669);

  // Error
  static const Color error = Color(0xFFBA1A1A);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);
}

class AqariTypography {
  AqariTypography._();

  static const TextStyle headlineXl = TextStyle(
    fontSize: 32,
    height: 40 / 32,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.64,
    color: AqariColors.onSurface,
  );

  static const TextStyle headlineLg = TextStyle(
    fontSize: 26,
    height: 34 / 26,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.39,
    color: AqariColors.onSurface,
  );

  static const TextStyle headlineMd = TextStyle(
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.22,
    color: AqariColors.onSurface,
  );

  static const TextStyle headlineSm = TextStyle(
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.09,
    color: AqariColors.onSurface,
  );

  static const TextStyle bodyLg = TextStyle(
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
    color: AqariColors.onSurface,
  );

  static const TextStyle bodyMd = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    color: AqariColors.onSurface,
  );

  static const TextStyle bodySm = TextStyle(
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w400,
    color: AqariColors.onSurfaceVariant,
  );

  static const TextStyle labelLg = TextStyle(
    fontSize: 14,
    height: 18 / 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.14,
    color: AqariColors.onSurface,
  );

  static const TextStyle labelMd = TextStyle(
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.24,
    color: AqariColors.onSurface,
  );

  static const TextStyle labelSm = TextStyle(
    fontSize: 10,
    height: 14 / 10,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.4,
    color: AqariColors.onSurfaceVariant,
  );
}

class AqariTheme {
  AqariTheme._();

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AqariColors.surface,
        colorScheme: const ColorScheme.light(
          primary: AqariColors.primaryContainer,
          onPrimary: AqariColors.onPrimary,
          secondary: AqariColors.secondary,
          onSecondary: AqariColors.onSecondary,
          surface: AqariColors.surface,
          onSurface: AqariColors.onSurface,
          error: AqariColors.error,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AqariColors.surface,
          foregroundColor: AqariColors.onSurface,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AqariColors.primaryContainer,
            foregroundColor: AqariColors.onPrimary,
          ),
        ),
      );
}
