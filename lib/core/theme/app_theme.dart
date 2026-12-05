import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_constants.dart';

/// Pengaturan tema Material 3 (Light & Dark) untuk 4 nuansa aplikasi.
/// Seluruh warna komponen diambil langsung dari [ColorScheme].
class AppTheme {
  AppTheme._();

  static ThemeData build({
    required AppNuansa nuansa,
    required Brightness brightness,
  }) {
    final colorScheme = colorSchemeFor(nuansa, brightness);
    final textTheme = _buildTextTheme(colorScheme);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: brightness,
      scaffoldBackgroundColor: colorScheme.surface,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: colorScheme.surfaceTint,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerLow,
        surfaceTintColor: colorScheme.surfaceTint,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primaryContainer,
          foregroundColor: colorScheme.onPrimaryContainer,
          elevation: 0,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          side: BorderSide(color: colorScheme.outline),
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.75),
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.error, width: 1.8),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        selectedColor: colorScheme.secondaryContainer,
        labelStyle: textTheme.labelMedium?.copyWith(
          color: colorScheme.onSurface,
        ),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: colorScheme.onSecondaryContainer,
        ),
        side: BorderSide(color: colorScheme.outlineVariant),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        indicatorColor: colorScheme.primaryContainer,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: colorScheme.onPrimaryContainer);
          }
          return IconThemeData(color: colorScheme.onSurfaceVariant);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        indicatorColor: colorScheme.primaryContainer,
        selectedIconTheme: IconThemeData(color: colorScheme.onPrimaryContainer),
        unselectedIconTheme: IconThemeData(color: colorScheme.onSurfaceVariant),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerHigh,
        surfaceTintColor: colorScheme.surfaceTint,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onInverseSurface,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant.withValues(alpha: 0.6),
        thickness: 1,
      ),
    );
  }

  /// Mengembalikan [ColorScheme] sesuai pilihan nuansa dan mode terang/gelap.
  static ColorScheme colorSchemeFor(AppNuansa nuansa, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    switch (nuansa) {
      case AppNuansa.rose:
        return isDark ? _roseDark : _roseLight;
      case AppNuansa.lavender:
        return isDark ? _lavenderDark : _lavenderLight;
      case AppNuansa.sage:
        return isDark ? _sageDark : _sageLight;
      case AppNuansa.ocean:
        return isDark ? _oceanDark : _oceanLight;
    }
  }

  /// Mengambil warna pratinjau utama untuk kartu pemilih nuansa.
  static Color previewPrimaryColor(AppNuansa nuansa) =>
      colorSchemeFor(nuansa, Brightness.light).primary;

  /// Mengambil warna pratinjau kartu untuk pemilih nuansa.
  static Color previewCardColor(AppNuansa nuansa) =>
      colorSchemeFor(nuansa, Brightness.light).surfaceContainerLow;

  static TextTheme _buildTextTheme(ColorScheme colorScheme) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
    ).textTheme.apply(
          bodyColor: colorScheme.onSurface,
          displayColor: colorScheme.onSurface,
        );

    TextStyle playfair(TextStyle? style, FontWeight weight) =>
        GoogleFonts.playfairDisplay(
          textStyle: style?.copyWith(fontWeight: weight),
        );

    TextStyle poppins(
      TextStyle? style, {
      FontWeight? fontWeight,
      double? height,
      Color? color,
    }) =>
        GoogleFonts.poppins(
          textStyle: style?.copyWith(
            fontWeight: fontWeight,
            height: height,
            color: color,
          ),
        );

    return base.copyWith(
      displayLarge: playfair(base.displayLarge, FontWeight.w700),
      displayMedium: playfair(base.displayMedium, FontWeight.w700),
      displaySmall: playfair(base.displaySmall, FontWeight.w700),
      headlineLarge: playfair(base.headlineLarge, FontWeight.w700),
      headlineMedium: playfair(base.headlineMedium, FontWeight.w700),
      headlineSmall: playfair(base.headlineSmall, FontWeight.w600),
      titleLarge: playfair(base.titleLarge, FontWeight.w700),
      titleMedium: poppins(base.titleMedium, fontWeight: FontWeight.w600),
      titleSmall: poppins(base.titleSmall, fontWeight: FontWeight.w600),
      bodyLarge: poppins(base.bodyLarge, height: 1.55),
      bodyMedium: poppins(base.bodyMedium, height: 1.5),
      bodySmall: poppins(base.bodySmall, color: colorScheme.onSurfaceVariant),
      labelLarge: poppins(base.labelLarge, fontWeight: FontWeight.w600),
      labelMedium: poppins(base.labelMedium),
      labelSmall: poppins(base.labelSmall),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. Dusty Rose (Bawaan)
  // Utama #C2577A | Latar #FFF7F8 | Kartu #FCE4EA | Sekunder #8E6C88
  // Aksen Sage #6D9574 | Teks #3B2A30
  // ---------------------------------------------------------------------------
  static const ColorScheme _roseLight = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFFC2577A),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFFAD7E2),
    onPrimaryContainer: Color(0xFF4A1328),
    secondary: Color(0xFF8E6C88),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFF0E0ED),
    onSecondaryContainer: Color(0xFF392335),
    tertiary: Color(0xFF6D9574),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFDCECDD),
    onTertiaryContainer: Color(0xFF1F3824),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    surface: Color(0xFFFFF7F8),
    onSurface: Color(0xFF3B2A30),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFCE4EA),
    surfaceContainer: Color(0xFFF9D9E2),
    surfaceContainerHigh: Color(0xFFF4CCD7),
    surfaceContainerHighest: Color(0xFFEDC0CD),
    onSurfaceVariant: Color(0xFF6A535C),
    outline: Color(0xFFA38690),
    outlineVariant: Color(0xFFE4C6CF),
    shadow: Color(0xFF28161C),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF463239),
    onInverseSurface: Color(0xFFFFEDF0),
    inversePrimary: Color(0xFFF5B2C6),
    surfaceTint: Color(0xFFC2577A),
  );

  static const ColorScheme _roseDark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFF29FB9),
    onPrimary: Color(0xFF53162D),
    primaryContainer: Color(0xFF7B2B49),
    onPrimaryContainer: Color(0xFFFFD9E3),
    secondary: Color(0xFFD3B4CD),
    onSecondary: Color(0xFF3B2437),
    secondaryContainer: Color(0xFF553B50),
    onSecondaryContainer: Color(0xFFF0DCEA),
    tertiary: Color(0xFFA7CDA9),
    onTertiary: Color(0xFF1A3620),
    tertiaryContainer: Color(0xFF335238),
    onTertiaryContainer: Color(0xFFCFEAD0),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF1B1216),
    onSurface: Color(0xFFF5E6EA),
    surfaceContainerLowest: Color(0xFF150D10),
    surfaceContainerLow: Color(0xFF261A1F),
    surfaceContainer: Color(0xFF2E2026),
    surfaceContainerHigh: Color(0xFF3A2930),
    surfaceContainerHighest: Color(0xFF46333B),
    onSurfaceVariant: Color(0xFFD1BAC2),
    outline: Color(0xFF998189),
    outlineVariant: Color(0xFF543F47),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFF5E6EA),
    onInverseSurface: Color(0xFF322228),
    inversePrimary: Color(0xFFC2577A),
    surfaceTint: Color(0xFFF29FB9),
  );

  // ---------------------------------------------------------------------------
  // 2. Soft Lavender
  // ---------------------------------------------------------------------------
  static const ColorScheme _lavenderLight = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF7A5FA0),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE9DDFB),
    onPrimaryContainer: Color(0xFF2D1B4E),
    secondary: Color(0xFF6F7E9E),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFE0E7F7),
    onSecondaryContainer: Color(0xFF212D44),
    tertiary: Color(0xFF6B9682),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFD8EFE4),
    onTertiaryContainer: Color(0xFF1A382B),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    surface: Color(0xFFF9F7FD),
    onSurface: Color(0xFF2C2538),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFEEE8F9),
    surfaceContainer: Color(0xFFE5DCF5),
    surfaceContainerHigh: Color(0xFFDDD1F0),
    surfaceContainerHighest: Color(0xFFD4C5EC),
    onSurfaceVariant: Color(0xFF5D536D),
    outline: Color(0xFF9185A4),
    outlineVariant: Color(0xFFD5CBE5),
    shadow: Color(0xFF1E1729),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF383045),
    onInverseSurface: Color(0xFFF3EEFA),
    inversePrimary: Color(0xFFCFB9F2),
    surfaceTint: Color(0xFF7A5FA0),
  );

  static const ColorScheme _lavenderDark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFCDB6F4),
    onPrimary: Color(0xFF361F59),
    primaryContainer: Color(0xFF52397A),
    onPrimaryContainer: Color(0xFFEBE0FF),
    secondary: Color(0xFFB5C4E4),
    onSecondary: Color(0xFF222E46),
    secondaryContainer: Color(0xFF3B4863),
    onSecondaryContainer: Color(0xFFDDE6FA),
    tertiary: Color(0xFFA2D2BC),
    onTertiary: Color(0xFF19382A),
    tertiaryContainer: Color(0xFF305342),
    onTertiaryContainer: Color(0xFFCDEEE0),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF16131D),
    onSurface: Color(0xFFECE6F5),
    surfaceContainerLowest: Color(0xFF110E16),
    surfaceContainerLow: Color(0xFF201C2B),
    surfaceContainer: Color(0xFF272233),
    surfaceContainerHigh: Color(0xFF322C40),
    surfaceContainerHighest: Color(0xFF3D364D),
    onSurfaceVariant: Color(0xFFC6BDD4),
    outline: Color(0xFF8E849F),
    outlineVariant: Color(0xFF4A4259),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFECE6F5),
    onInverseSurface: Color(0xFF2C2638),
    inversePrimary: Color(0xFF7A5FA0),
    surfaceTint: Color(0xFFCDB6F4),
  );

  // ---------------------------------------------------------------------------
  // 3. Calm Sage
  // ---------------------------------------------------------------------------
  static const ColorScheme _sageLight = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF4E7D63),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFD4ECDC),
    onPrimaryContainer: Color(0xFF113321),
    secondary: Color(0xFF6B7F75),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFDDE7E1),
    onSecondaryContainer: Color(0xFF213129),
    tertiary: Color(0xFFB57B84),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFF6DFE2),
    onTertiaryContainer: Color(0xFF432127),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    surface: Color(0xFFF6FAF7),
    onSurface: Color(0xFF223029),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFE7F1EA),
    surfaceContainer: Color(0xFFDCEADF),
    surfaceContainerHigh: Color(0xFFD1E2D5),
    surfaceContainerHighest: Color(0xFFC6DACA),
    onSurfaceVariant: Color(0xFF4E6157),
    outline: Color(0xFF7E9387),
    outlineVariant: Color(0xFFC2D4C9),
    shadow: Color(0xFF14211A),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF2C3B33),
    onInverseSurface: Color(0xFFEDF5EF),
    inversePrimary: Color(0xFFA7D3B7),
    surfaceTint: Color(0xFF4E7D63),
  );

  static const ColorScheme _sageDark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFA3D3B5),
    onPrimary: Color(0xFF143724),
    primaryContainer: Color(0xFF2C553E),
    onPrimaryContainer: Color(0xFFCFF0DB),
    secondary: Color(0xFFB2C7BC),
    onSecondary: Color(0xFF21332A),
    secondaryContainer: Color(0xFF394D43),
    onSecondaryContainer: Color(0xFFD9EAE0),
    tertiary: Color(0xFFE5B3BA),
    onTertiary: Color(0xFF442228),
    tertiaryContainer: Color(0xFF633A41),
    onTertiaryContainer: Color(0xFFFADDE1),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF111814),
    onSurface: Color(0xFFE2EDE6),
    surfaceContainerLowest: Color(0xFF0C120E),
    surfaceContainerLow: Color(0xFF19231D),
    surfaceContainer: Color(0xFF202C25),
    surfaceContainerHigh: Color(0xFF2A372F),
    surfaceContainerHighest: Color(0xFF34433A),
    onSurfaceVariant: Color(0xFFB5C7BC),
    outline: Color(0xFF7F9387),
    outlineVariant: Color(0xFF3D4E44),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFE2EDE6),
    onInverseSurface: Color(0xFF223029),
    inversePrimary: Color(0xFF4E7D63),
    surfaceTint: Color(0xFFA3D3B5),
  );

  // ---------------------------------------------------------------------------
  // 4. Serene Ocean
  // ---------------------------------------------------------------------------
  static const ColorScheme _oceanLight = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF3B769A),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFD2E9F8),
    onPrimaryContainer: Color(0xFF0F2E42),
    secondary: Color(0xFF5D7A8E),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFDCE8F1),
    onSecondaryContainer: Color(0xFF1C2F3D),
    tertiary: Color(0xFF68947D),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFD8EFE3),
    onTertiaryContainer: Color(0xFF1A3628),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    surface: Color(0xFFF5FAFD),
    onSurface: Color(0xFF1E2D38),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFE5F0F7),
    surfaceContainer: Color(0xFFDAE9F3),
    surfaceContainerHigh: Color(0xFFCEE1EE),
    surfaceContainerHighest: Color(0xFFC2D9E9),
    onSurfaceVariant: Color(0xFF4C606E),
    outline: Color(0xFF7D93A2),
    outlineVariant: Color(0xFFC0D3E0),
    shadow: Color(0xFF111E27),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF2A3944),
    onInverseSurface: Color(0xFFECF4FA),
    inversePrimary: Color(0xFF9ECDE9),
    surfaceTint: Color(0xFF3B769A),
  );

  static const ColorScheme _oceanDark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF96CBEB),
    onPrimary: Color(0xFF103248),
    primaryContainer: Color(0xFF244F6B),
    onPrimaryContainer: Color(0xFFCFE9FA),
    secondary: Color(0xFFADC4D6),
    onSecondary: Color(0xFF1B2E3C),
    secondaryContainer: Color(0xFF334959),
    onSecondaryContainer: Color(0xFFD9E7F2),
    tertiary: Color(0xFF9ED0B6),
    onTertiary: Color(0xFF173627),
    tertiaryContainer: Color(0xFF2D5140),
    onTertiaryContainer: Color(0xFFCAEEDE),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF10171D),
    onSurface: Color(0xFFE1ECF3),
    surfaceContainerLowest: Color(0xFF0B1116),
    surfaceContainerLow: Color(0xFF18222B),
    surfaceContainer: Color(0xFF1E2A35),
    surfaceContainerHigh: Color(0xFF283542),
    surfaceContainerHighest: Color(0xFF324150),
    onSurfaceVariant: Color(0xFFB2C4D0),
    outline: Color(0xFF7D919E),
    outlineVariant: Color(0xFF3B4B57),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFE1ECF3),
    onInverseSurface: Color(0xFF1E2D38),
    inversePrimary: Color(0xFF3B769A),
    surfaceTint: Color(0xFF96CBEB),
  );
}
