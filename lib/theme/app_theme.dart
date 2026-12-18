import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palet warna resmi EcoBank Design System (Aksen, Semantik, Light, Dark).
abstract final class AppColors {
  // ── Aksen & Status Semantik ───────────────────────────────────────────────
  static const Color accent = Color(0xFF087F5B);
  static const Color success = Color(0xFF16A36A);
  static const Color onSuccess = Color(0xFF282828);
  static const Color successContainer = Color(0xFFDDF5E9);
  static const Color onSuccessContainer = Color(0xFF087C59);
  static const Color warning = Color(0xFFF4A340);
  static const Color onWarning = Color(0xFF172B24);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color onWarningContainer = Color(0xFF92400E);

  // ── Light Mode ────────────────────────────────────────────────────────────
  static const Color lightPrimary = Color(0xFF087F5B);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFFDDF5E9);
  static const Color lightOnPrimaryContainer = Color(0xFF087C59);
  static const Color lightSecondary = Color(0xFF172B24);
  static const Color lightOnSecondary = Color(0xFFFFFFFF);
  static const Color lightSecondaryContainer = Color(0xFFE6EFEA);
  static const Color lightOnSecondaryContainer = Color(0xFF172B24);
  static const Color lightError = Color(0xFFE45757);
  static const Color lightOnError = Color(0xFF1F1F1F);
  static const Color lightErrorContainer = Color(0xFFFEE2E2);
  static const Color lightOnErrorContainer = Color(0xFF991B1B);
  static const Color lightBackground = Color(0xFFF8FAF9);
  static const Color lightOnBackground = Color(0xFF172B24);
  static const Color lightSurface = Color(0xFFF8FAF9);
  static const Color lightSurfaceLowest = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainerLow = Color(0xFFF1F5F3);
  static const Color lightSurfaceContainer = Color(0xFFE8EFEA);
  static const Color lightSurfaceContainerHigh = Color(0xFFDCE6E0);
  static const Color lightOnSurface = Color(0xFF172B24);
  static const Color lightOnSurfaceVariant = Color(0xFF5C6B64);
  static const Color lightOutline = Color(0xFF77857E);
  static const Color lightOutlineVariant = Color(0xFFD5E0DA);

  // ── Dark Mode ─────────────────────────────────────────────────────────────
  static const Color darkPrimary = Color(0xFF34D399);
  static const Color darkOnPrimary = Color(0xFF052E20);
  static const Color darkPrimaryContainer = Color(0xFF065F46);
  static const Color darkOnPrimaryContainer = Color(0xFFDDF5E9);
  static const Color darkSecondary = Color(0xFFA7F3D0);
  static const Color darkOnSecondary = Color(0xFF052E20);
  static const Color darkSecondaryContainer = Color(0xFF1F332B);
  static const Color darkOnSecondaryContainer = Color(0xFFDDF5E9);
  static const Color darkError = Color(0xFFFCA5A5);
  static const Color darkOnError = Color(0xFF7F1D1D);
  static const Color darkErrorContainer = Color(0xFF991B1B);
  static const Color darkOnErrorContainer = Color(0xFFFEE2E2);
  static const Color darkBackground = Color(0xFF0F1714);
  static const Color darkOnBackground = Color(0xFFE8EFEA);
  static const Color darkSurface = Color(0xFF0F1714);
  static const Color darkSurfaceLowest = Color(0xFF141F1B);
  static const Color darkSurfaceContainerLowest = Color(0xFF141F1B);
  static const Color darkSurfaceContainerLow = Color(0xFF192621);
  static const Color darkSurfaceContainer = Color(0xFF1F2E28);
  static const Color darkSurfaceContainerHigh = Color(0xFF273932);
  static const Color darkOnSurface = Color(0xFFE8EFEA);
  static const Color darkOnSurfaceVariant = Color(0xFF9FB0A8);
  static const Color darkOutline = Color(0xFF77857E);
  static const Color darkOutlineVariant = Color(0xFF2C3E36);
}

/// Ekstensi tema untuk token warna semantik & permukaan tambahan EcoBank.
@immutable
class EcoBankColors extends ThemeExtension<EcoBankColors> {
  const EcoBankColors({
    required this.accent,
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.surfaceLowest,
  });

  final Color accent;
  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color surfaceLowest;

  static const EcoBankColors light = EcoBankColors(
    accent: AppColors.accent,
    success: AppColors.success,
    onSuccess: AppColors.onSuccess,
    successContainer: AppColors.successContainer,
    onSuccessContainer: AppColors.onSuccessContainer,
    warning: AppColors.warning,
    onWarning: AppColors.onWarning,
    warningContainer: AppColors.warningContainer,
    onWarningContainer: AppColors.onWarningContainer,
    surfaceLowest: AppColors.lightSurfaceLowest,
  );

  static const EcoBankColors dark = EcoBankColors(
    accent: AppColors.darkPrimary,
    success: AppColors.success,
    onSuccess: AppColors.onSuccess,
    successContainer: AppColors.darkPrimaryContainer,
    onSuccessContainer: AppColors.darkOnPrimaryContainer,
    warning: AppColors.warning,
    onWarning: AppColors.onWarning,
    warningContainer: AppColors.warningContainer,
    onWarningContainer: AppColors.onWarningContainer,
    surfaceLowest: AppColors.darkSurfaceLowest,
  );

  @override
  EcoBankColors copyWith({
    Color? accent,
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? surfaceLowest,
  }) {
    return EcoBankColors(
      accent: accent ?? this.accent,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      surfaceLowest: surfaceLowest ?? this.surfaceLowest,
    );
  }

  @override
  EcoBankColors lerp(ThemeExtension<EcoBankColors>? other, double t) {
    if (other is! EcoBankColors) return this;
    return EcoBankColors(
      accent: Color.lerp(accent, other.accent, t)!,
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
      surfaceLowest: Color.lerp(surfaceLowest, other.surfaceLowest, t)!,
    );
  }
}

/// Token spacing & aturan layout Fluid Mobile Grid (viewport referensi 390px).
abstract final class AppSpacing {
  static const double gutterXs = 4.0;
  static const double gutterSm = 8.0;
  static const double gutterMd = 12.0;
  static const double gutterLg = 16.0;
  static const double gutterXl = 20.0;
  static const double section = 24.0;
  static const double pageMargin = 16.0;

  static const double mobileViewportWidth = 390.0;
  static const double mobileViewportHeight = 884.0;

  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: pageMargin,
    vertical: gutterXl,
  );
  static const EdgeInsets cardPadding = EdgeInsets.all(gutterXl);
  static const EdgeInsets inputPadding = EdgeInsets.all(gutterMd);
}

/// Token border radius EcoBank.
abstract final class AppRadius {
  static const double sm = 8.0;

  /// Nilai `DEFAULT` (`12px`) untuk tombol dan chip.
  static const double regular = 12.0;
  static const double md = 16.0;
  static const double lg = 20.0;
  static const double xl = 24.0;
  static const double full = 9999.0;

  static const BorderRadius borderSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius borderDefault = BorderRadius.all(
    Radius.circular(regular),
  );
  static const BorderRadius borderMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius borderLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius borderXl = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius borderFull = BorderRadius.all(
    Radius.circular(full),
  );
}

/// Token elevasi & bayangan halus (`shadow-sm`).
abstract final class AppShadows {
  static const List<BoxShadow> none = <BoxShadow>[];

  static const List<BoxShadow> sm = <BoxShadow>[
    BoxShadow(
      color: Color(0x0D000000),
      blurRadius: 2.0,
      offset: Offset(0, 1),
    ),
  ];
}

/// Token durasi dan kurva animasi EcoBank.
abstract final class AppMotion {
  static const Duration stateChangeDuration = Duration(milliseconds: 100);
  static const Duration surfaceEnterDuration = Duration(milliseconds: 250);
  static const Duration surfaceExitDuration = Duration(milliseconds: 150);

  static const Curve stateChangeCurve = Curves.easeOut;
  static const Curve surfaceEnterCurve = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve surfaceExitCurve = Cubic(0.3, 0.0, 1.0, 1.0);
}

/// Token tipografi EcoBank (Plus Jakarta Sans & Inter).
abstract final class AppTypography {
  static TextStyle displayLg({Color? color}) => GoogleFonts.plusJakartaSans(
    fontSize: 36,
    fontWeight: FontWeight.w700,
    height: 44 / 36,
    letterSpacing: -0.5,
    color: color,
  );

  static TextStyle displayLgMobile({Color? color}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 34 / 28,
        letterSpacing: -0.5,
        color: color,
      );

  static TextStyle headlineLg({Color? color}) => GoogleFonts.plusJakartaSans(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 28 / 22,
    letterSpacing: -0.25,
    color: color,
  );

  static TextStyle headlineMd({Color? color}) => GoogleFonts.plusJakartaSans(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 24 / 18,
    letterSpacing: -0.15,
    color: color,
  );

  static TextStyle titleMd({Color? color}) => GoogleFonts.plusJakartaSans(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 20 / 15,
    letterSpacing: 0,
    color: color,
  );

  static TextStyle bodyLg({Color? color}) => GoogleFonts.inter(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 22 / 15,
    letterSpacing: 0,
    color: color,
  );

  static TextStyle bodyMd({Color? color}) => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
    letterSpacing: 0,
    color: color,
  );

  static TextStyle bodySm({Color? color}) => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 16 / 12,
    letterSpacing: 0.1,
    color: color,
  );

  static TextStyle labelLg({Color? color}) => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 20 / 14,
    letterSpacing: 0,
    color: color,
  );

  static TextStyle labelSm({Color? color}) => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
    letterSpacing: 0.1,
    color: color,
  );

  static TextStyle metricLg({Color? color}) => GoogleFonts.plusJakartaSans(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 34 / 28,
    letterSpacing: -0.5,
    color: color,
  );

  static TextStyle metricMd({Color? color}) => GoogleFonts.plusJakartaSans(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 22 / 16,
    letterSpacing: -0.2,
    color: color,
  );

  static TextStyle metricSm({Color? color}) => GoogleFonts.inter(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 18 / 13,
    letterSpacing: 0,
    color: color,
  );

  /// Membangun [TextTheme] lengkap untuk [ColorScheme] aktif.
  static TextTheme buildTextTheme(ColorScheme colorScheme) {
    final primaryText = colorScheme.onSurface;
    final secondaryText = colorScheme.onSurfaceVariant;

    return TextTheme(
      displayLarge: displayLg(color: primaryText),
      displayMedium: displayLgMobile(color: primaryText),
      displaySmall: displayLgMobile(color: primaryText),
      headlineLarge: headlineLg(color: primaryText),
      headlineMedium: headlineMd(color: primaryText),
      headlineSmall: headlineMd(color: primaryText),
      titleLarge: headlineMd(color: primaryText),
      titleMedium: titleMd(color: primaryText),
      titleSmall: labelLg(color: primaryText),
      bodyLarge: bodyLg(color: primaryText),
      bodyMedium: bodyMd(color: secondaryText),
      bodySmall: bodySm(color: secondaryText),
      labelLarge: labelLg(color: primaryText),
      labelMedium: labelSm(color: primaryText),
      labelSmall: labelSm(color: secondaryText),
    );
  }
}

/// Tema utama aplikasi EcoBank (Light & Dark Mode).
abstract final class AppTheme {
  static const ColorScheme _lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.lightPrimary,
    onPrimary: AppColors.lightOnPrimary,
    primaryContainer: AppColors.lightPrimaryContainer,
    onPrimaryContainer: AppColors.lightOnPrimaryContainer,
    secondary: AppColors.lightSecondary,
    onSecondary: AppColors.lightOnSecondary,
    secondaryContainer: AppColors.lightSecondaryContainer,
    onSecondaryContainer: AppColors.lightOnSecondaryContainer,
    error: AppColors.lightError,
    onError: AppColors.lightOnError,
    errorContainer: AppColors.lightErrorContainer,
    onErrorContainer: AppColors.lightOnErrorContainer,
    surface: AppColors.lightSurface,
    onSurface: AppColors.lightOnSurface,
    onSurfaceVariant: AppColors.lightOnSurfaceVariant,
    surfaceContainerLowest: AppColors.lightSurfaceContainerLowest,
    surfaceContainerLow: AppColors.lightSurfaceContainerLow,
    surfaceContainer: AppColors.lightSurfaceContainer,
    surfaceContainerHigh: AppColors.lightSurfaceContainerHigh,
    outline: AppColors.lightOutline,
    outlineVariant: AppColors.lightOutlineVariant,
  );

  static const ColorScheme _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.darkPrimary,
    onPrimary: AppColors.darkOnPrimary,
    primaryContainer: AppColors.darkPrimaryContainer,
    onPrimaryContainer: AppColors.darkOnPrimaryContainer,
    secondary: AppColors.darkSecondary,
    onSecondary: AppColors.darkOnSecondary,
    secondaryContainer: AppColors.darkSecondaryContainer,
    onSecondaryContainer: AppColors.darkOnSecondaryContainer,
    error: AppColors.darkError,
    onError: AppColors.darkOnError,
    errorContainer: AppColors.darkErrorContainer,
    onErrorContainer: AppColors.darkOnErrorContainer,
    surface: AppColors.darkSurface,
    onSurface: AppColors.darkOnSurface,
    onSurfaceVariant: AppColors.darkOnSurfaceVariant,
    surfaceContainerLowest: AppColors.darkSurfaceContainerLowest,
    surfaceContainerLow: AppColors.darkSurfaceContainerLow,
    surfaceContainer: AppColors.darkSurfaceContainer,
    surfaceContainerHigh: AppColors.darkSurfaceContainerHigh,
    outline: AppColors.darkOutline,
    outlineVariant: AppColors.darkOutlineVariant,
  );

  static ThemeData get light =>
      _buildTheme(_lightColorScheme, EcoBankColors.light);

  static ThemeData get dark => _buildTheme(_darkColorScheme, EcoBankColors.dark);

  static ThemeData _buildTheme(
    ColorScheme colorScheme,
    EcoBankColors ecoColors,
  ) {
    final textTheme = AppTypography.buildTextTheme(colorScheme);

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[ecoColors],
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.headlineMd(color: colorScheme.onSurface),
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerLowest,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.borderLg,
          side: BorderSide(color: colorScheme.outlineVariant, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          textStyle: AppTypography.labelLg(),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterXl,
            vertical: AppSpacing.gutterMd,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.borderDefault,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: 0,
          textStyle: AppTypography.labelLg(),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterXl,
            vertical: AppSpacing.gutterMd,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.borderDefault,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          textStyle: AppTypography.labelLg(),
          side: BorderSide(color: colorScheme.outlineVariant),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterXl,
            vertical: AppSpacing.gutterMd,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.borderDefault,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          textStyle: AppTypography.labelLg(),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.borderDefault,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        contentPadding: AppSpacing.inputPadding,
        hintStyle: AppTypography.bodyMd(color: colorScheme.onSurfaceVariant),
        labelStyle: AppTypography.labelLg(color: colorScheme.onSurface),
        border: OutlineInputBorder(
          borderRadius: AppRadius.borderDefault,
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.borderDefault,
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.borderDefault,
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.borderDefault,
          borderSide: BorderSide(color: colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.borderDefault,
          borderSide: BorderSide(color: colorScheme.error, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        selectedColor: colorScheme.primaryContainer,
        labelStyle: AppTypography.labelSm(color: colorScheme.onSurface),
        side: BorderSide(color: colorScheme.outlineVariant),
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.borderFull,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
