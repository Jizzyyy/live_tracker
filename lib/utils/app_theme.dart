import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Semantic editorial color tokens adapting between Warm Alabaster (Light)
/// and Warm Charcoal (Dark), inspired by Smart Klip's Warm Minimalism.
@immutable
class EditorialColors extends ThemeExtension<EditorialColors> {
  const EditorialColors({
    required this.canvas,
    required this.surface,
    required this.surfaceElevated,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.hairlineBorder,
    required this.glassTint,
    required this.pillPrimaryBg,
    required this.pillPrimaryFg,
    required this.pillSecondaryBg,
    required this.pillSecondaryFg,
    required this.statusOnline,
    required this.statusWarning,
    required this.statusDanger,
    required this.routeAccent,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceElevated;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color hairlineBorder;
  final Color glassTint;
  final Color pillPrimaryBg;
  final Color pillPrimaryFg;
  final Color pillSecondaryBg;
  final Color pillSecondaryFg;
  final Color statusOnline;
  final Color statusWarning;
  final Color statusDanger;
  final Color routeAccent;

  static const EditorialColors light = EditorialColors(
    canvas: Color(0xFFF4F3F0),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFFAF9F6),
    inkPrimary: Color(0xFF111111),
    inkSecondary: Color(0xFF76736E),
    hairlineBorder: Color(0x14111111),
    glassTint: Color(0xD9FFFFFF),
    pillPrimaryBg: Color(0xFF111111),
    pillPrimaryFg: Color(0xFFF5F4F0),
    pillSecondaryBg: Color(0xFFEAE8E3),
    pillSecondaryFg: Color(0xFF111111),
    statusOnline: Color(0xFF15803D),
    statusWarning: Color(0xFFB45309),
    statusDanger: Color(0xFFDC2626),
    routeAccent: Color(0xFF111111),
  );

  static const EditorialColors dark = EditorialColors(
    canvas: Color(0xFF121211),
    surface: Color(0xFF1C1C1A),
    surfaceElevated: Color(0xFF242421),
    inkPrimary: Color(0xFFF5F4F0),
    inkSecondary: Color(0xFF9A968F),
    hairlineBorder: Color(0x1FFFFFFF),
    glassTint: Color(0xCC1C1C1A),
    pillPrimaryBg: Color(0xFFF5F4F0),
    pillPrimaryFg: Color(0xFF111111),
    pillSecondaryBg: Color(0xFF2A2A27),
    pillSecondaryFg: Color(0xFFF5F4F0),
    statusOnline: Color(0xFF4ADE80),
    statusWarning: Color(0xFFFBBF24),
    statusDanger: Color(0xFFF87171),
    routeAccent: Color(0xFFF5F4F0),
  );

  @override
  EditorialColors copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceElevated,
    Color? inkPrimary,
    Color? inkSecondary,
    Color? hairlineBorder,
    Color? glassTint,
    Color? pillPrimaryBg,
    Color? pillPrimaryFg,
    Color? pillSecondaryBg,
    Color? pillSecondaryFg,
    Color? statusOnline,
    Color? statusWarning,
    Color? statusDanger,
    Color? routeAccent,
  }) {
    return EditorialColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      inkPrimary: inkPrimary ?? this.inkPrimary,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      hairlineBorder: hairlineBorder ?? this.hairlineBorder,
      glassTint: glassTint ?? this.glassTint,
      pillPrimaryBg: pillPrimaryBg ?? this.pillPrimaryBg,
      pillPrimaryFg: pillPrimaryFg ?? this.pillPrimaryFg,
      pillSecondaryBg: pillSecondaryBg ?? this.pillSecondaryBg,
      pillSecondaryFg: pillSecondaryFg ?? this.pillSecondaryFg,
      statusOnline: statusOnline ?? this.statusOnline,
      statusWarning: statusWarning ?? this.statusWarning,
      statusDanger: statusDanger ?? this.statusDanger,
      routeAccent: routeAccent ?? this.routeAccent,
    );
  }

  @override
  EditorialColors lerp(ThemeExtension<EditorialColors>? other, double t) {
    if (other is! EditorialColors) return this;
    return EditorialColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      inkPrimary: Color.lerp(inkPrimary, other.inkPrimary, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      hairlineBorder: Color.lerp(hairlineBorder, other.hairlineBorder, t)!,
      glassTint: Color.lerp(glassTint, other.glassTint, t)!,
      pillPrimaryBg: Color.lerp(pillPrimaryBg, other.pillPrimaryBg, t)!,
      pillPrimaryFg: Color.lerp(pillPrimaryFg, other.pillPrimaryFg, t)!,
      pillSecondaryBg: Color.lerp(pillSecondaryBg, other.pillSecondaryBg, t)!,
      pillSecondaryFg: Color.lerp(pillSecondaryFg, other.pillSecondaryFg, t)!,
      statusOnline: Color.lerp(statusOnline, other.statusOnline, t)!,
      statusWarning: Color.lerp(statusWarning, other.statusWarning, t)!,
      statusDanger: Color.lerp(statusDanger, other.statusDanger, t)!,
      routeAccent: Color.lerp(routeAccent, other.routeAccent, t)!,
    );
  }
}

class AppTheme {
  /// Returns semantic [EditorialColors] for the current [BuildContext].
  static EditorialColors of(BuildContext context) {
    final ext = Theme.of(context).extension<EditorialColors>();
    if (ext != null) return ext;
    return Theme.of(context).brightness == Brightness.dark
        ? EditorialColors.dark
        : EditorialColors.light;
  }

  // Refined Editorial Semantic Accents (aliased for incremental migration)
  static const Color primaryCyan = Color(0xFF0F766E);
  static const Color secondaryGreen = Color(0xFF15803D);
  static const Color warningAmber = Color(0xFFB45309);
  static const Color dangerRed = Color(0xFFDC2626);
  static const Color accentOrange = Color(0xFFD97706);
  static const Color accentBlue = Color(0xFF111111);

  // Warm Charcoal Dark Palette
  static const Color darkCanvas = Color(0xFF121211);
  static const Color darkSurface = Color(0xFF1C1C1A);
  static const Color darkCard = Color(0xFF242421);
  static const Color darkBorder = Color(0x1FFFFFFF);

  // Warm Alabaster Light Palette
  static const Color lightCanvas = Color(0xFFF4F3F0);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFAF9F6);
  static const Color lightBorder = Color(0x14111111);
  static const Color textDark = Color(0xFF111111);
  static const Color textLight = Color(0xFFF5F4F0);

  // Design Tokens: Border Radius (Aligned with Smart Klip)
  static const double rSm = 8.0;
  static const double rMd = 12.0;
  static const double rLg = 16.0;
  static const double rInner = 16.0;
  static const double rXl = 20.0;
  static const double rCard = 22.0;
  static const double r2Xl = 24.0;
  static const double rSheet = 28.0;
  static const double rHub = 32.0;
  static const double rPill = 999.0;

  static final BorderRadius borderRadiusSm = BorderRadius.circular(rSm);
  static final BorderRadius borderRadiusMd = BorderRadius.circular(rMd);
  static final BorderRadius borderRadiusLg = BorderRadius.circular(rLg);
  static final BorderRadius borderRadiusInner = BorderRadius.circular(rInner);
  static final BorderRadius borderRadiusXl = BorderRadius.circular(rXl);
  static final BorderRadius borderRadiusCard = BorderRadius.circular(rCard);
  static final BorderRadius borderRadius2Xl = BorderRadius.circular(r2Xl);
  static const BorderRadius borderRadiusSheet =
      BorderRadius.vertical(top: Radius.circular(rSheet));
  static final BorderRadius borderRadiusHub = BorderRadius.circular(rHub);
  static final BorderRadius borderRadiusPill = BorderRadius.circular(rPill);

  // Design Tokens: EdgeInsets Spacing
  static const EdgeInsets paddingScreen =
      EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0);
  static const EdgeInsets paddingModal = EdgeInsets.fromLTRB(20, 16, 20, 24);
  static const EdgeInsets paddingCard = EdgeInsets.all(16.0);
  static const EdgeInsets paddingCardLg = EdgeInsets.all(20.0);
  static const EdgeInsets paddingPill =
      EdgeInsets.symmetric(horizontal: 12, vertical: 6);

  // Design Tokens: SizedBox Spacers
  static const SizedBox gap4 = SizedBox(width: 4, height: 4);
  static const SizedBox gap8 = SizedBox(width: 8, height: 8);
  static const SizedBox gap12 = SizedBox(width: 12, height: 12);
  static const SizedBox gap16 = SizedBox(width: 16, height: 16);
  static const SizedBox gap20 = SizedBox(width: 20, height: 20);
  static const SizedBox gap24 = SizedBox(width: 24, height: 24);
  static const SizedBox gap32 = SizedBox(width: 32, height: 32);

  static ThemeData get darkTheme => _buildTheme(
        brightness: Brightness.dark,
        colors: EditorialColors.dark,
      );

  static ThemeData get lightTheme => _buildTheme(
        brightness: Brightness.light,
        colors: EditorialColors.light,
      );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required EditorialColors colors,
  }) {
    final isDark = brightness == Brightness.dark;
    final base = isDark ? ThemeData.dark() : ThemeData.light();

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: colors.canvas,
      extensions: [colors],
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: colors.pillPrimaryBg,
        onPrimary: colors.pillPrimaryFg,
        secondary: colors.statusOnline,
        onSecondary: colors.pillPrimaryFg,
        tertiary: colors.statusWarning,
        error: colors.statusDanger,
        onError: Colors.white,
        surface: colors.surface,
        onSurface: colors.inkPrimary,
      ),
      textTheme: GoogleFonts.interTextTheme(base.textTheme).copyWith(
        displaySmall: GoogleFonts.newsreader(
          color: colors.inkPrimary,
          fontSize: 32,
          fontWeight: FontWeight.w500,
          height: 1.15,
        ),
        headlineMedium: GoogleFonts.newsreader(
          color: colors.inkPrimary,
          fontSize: 26,
          fontWeight: FontWeight.w500,
          height: 1.2,
        ),
        titleLarge: GoogleFonts.newsreader(
          color: colors.inkPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 22,
        ),
        titleMedium: GoogleFonts.inter(
          color: colors.inkPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
        bodyLarge: GoogleFonts.inter(
          color: colors.inkPrimary,
          fontSize: 15,
          height: 1.45,
        ),
        bodyMedium: GoogleFonts.inter(
          color: colors.inkSecondary,
          fontSize: 14,
          height: 1.45,
        ),
        labelLarge: GoogleFonts.inter(
          color: colors.inkPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        labelSmall: GoogleFonts.inter(
          color: colors.inkSecondary,
          fontSize: 11,
          letterSpacing: 1.1,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: colors.inkPrimary),
        titleTextStyle: GoogleFonts.newsreader(
          color: colors.inkPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w600,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.hairlineBorder,
        thickness: 0.8,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceElevated,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: GoogleFonts.inter(
          color: colors.inkSecondary,
          fontSize: 13,
        ),
        hintStyle: GoogleFonts.inter(
          color: colors.inkSecondary.withValues(alpha: 0.7),
          fontSize: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(rInner),
          borderSide: BorderSide(color: colors.hairlineBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(rInner),
          borderSide: BorderSide(color: colors.hairlineBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(rInner),
          borderSide: BorderSide(color: colors.inkPrimary, width: 1.4),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.pillPrimaryBg,
          foregroundColor: colors.pillPrimaryFg,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: const StadiumBorder(),
          textStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.inkPrimary,
          side: BorderSide(color: colors.hairlineBorder, width: 1),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: const StadiumBorder(),
          textStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: borderRadiusSheet),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.pillPrimaryFg;
          }
          return colors.inkSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.pillPrimaryBg;
          }
          return colors.pillSecondaryBg;
        }),
        trackOutlineColor: WidgetStateProperty.all(colors.hairlineBorder),
      ),
    );
  }
}

class AppTextStyles {
  /// Editorial serif display for screen headers and hero titles.
  static TextStyle editorialDisplay({
    double fontSize = 30,
    Color? color,
    FontWeight fontWeight = FontWeight.w500,
  }) =>
      GoogleFonts.newsreader(
        fontSize: fontSize,
        color: color,
        fontWeight: fontWeight,
        height: 1.15,
      );

  /// Editorial serif headline for section headers and modal sheet titles.
  static TextStyle editorialHeadline({
    double fontSize = 22,
    Color? color,
    FontWeight fontWeight = FontWeight.w600,
  }) =>
      GoogleFonts.newsreader(
        fontSize: fontSize,
        color: color,
        fontWeight: fontWeight,
        height: 1.2,
      );

  /// HUD & Telemetry Labels (Inter with tabular figures & tracking).
  static TextStyle hudLabel({
    double fontSize = 11,
    Color? color,
    double letterSpacing = 1.1,
    FontWeight fontWeight = FontWeight.w600,
  }) =>
      GoogleFonts.inter(
        fontSize: fontSize,
        color: color,
        letterSpacing: letterSpacing,
        fontWeight: fontWeight,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// Digital Tabular Metrics (Inter with tabular figures for zero jitter).
  static TextStyle monoMetric({
    double fontSize = 14,
    Color? color,
    FontWeight fontWeight = FontWeight.w700,
  }) =>
      GoogleFonts.inter(
        fontSize: fontSize,
        color: color,
        fontWeight: fontWeight,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// Clean UI Titles & Body (Inter).
  static TextStyle title({
    double fontSize = 17,
    Color? color,
    FontWeight fontWeight = FontWeight.w600,
  }) =>
      GoogleFonts.inter(
        fontSize: fontSize,
        color: color,
        fontWeight: fontWeight,
      );

  static TextStyle body({
    double fontSize = 14,
    Color? color,
    FontWeight fontWeight = FontWeight.normal,
  }) =>
      GoogleFonts.inter(
        fontSize: fontSize,
        color: color,
        fontWeight: fontWeight,
        height: 1.4,
      );

  static TextStyle caption({
    double fontSize = 11,
    Color? color,
    FontWeight fontWeight = FontWeight.w500,
  }) =>
      GoogleFonts.inter(
        fontSize: fontSize,
        color: color,
        fontWeight: fontWeight,
      );
}
