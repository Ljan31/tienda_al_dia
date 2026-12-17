import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Escala tipográfica de TiendaAlDía (Plus Jakarta Sans).
abstract final class AppTypography {
  static const _tabularFigures = [FontFeature.tabularFigures()];

  /// [TextTheme] base, sin colores: los aplica `AppTheme`.
  static TextTheme get textTheme => TextTheme(
    displayLarge: _style(40, FontWeight.w700, 1.2),
    displayMedium: _style(34, FontWeight.w700, 1.2),
    displaySmall: _style(30, FontWeight.w700, 1.2),
    headlineLarge: _style(28, FontWeight.w700, 1.25),
    headlineMedium: _style(24, FontWeight.w700, 1.25),
    headlineSmall: _style(22, FontWeight.w600, 1.3),
    titleLarge: _style(20, FontWeight.w600, 1.3),
    titleMedium: _style(17, FontWeight.w600, 1.35),
    titleSmall: _style(15, FontWeight.w600, 1.35),
    bodyLarge: _style(16, FontWeight.w400, 1.45),
    bodyMedium: _style(15, FontWeight.w400, 1.45),
    bodySmall: _style(13, FontWeight.w400, 1.4),
    labelLarge: _style(16, FontWeight.w600, 1.25),
    labelMedium: _style(13, FontWeight.w600, 1.25),
    labelSmall: _style(12, FontWeight.w500, 1.25),
  );

  /// Devuelve [base] con cifras tabulares (precios, cantidades, totales).
  static TextStyle numeric(TextStyle? base) =>
      (base ?? const TextStyle()).copyWith(fontFeatures: _tabularFigures);

  static TextStyle _style(double size, FontWeight weight, double height) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: weight,
        height: height,
        fontFeatures: _tabularFigures,
      );
}
