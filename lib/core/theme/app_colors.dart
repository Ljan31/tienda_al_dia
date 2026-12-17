import 'dart:ui';

/// Paleta de TiendaAlDía, pensada para alto contraste en tiendas de barrio.
abstract final class AppColors {
  /// Verde Esmeralda: ventas y acción principal.
  static const primary = Color(0xFF0F766E);

  /// Variante clara del primario, para contenedores y selección.
  static const primaryLight = Color(0xFFCCFBF1);

  /// Variante oscura del primario, para texto sobre [primaryLight].
  static const primaryDark = Color(0xFF134E4A);

  /// Azul Pizarra: compras e inventario.
  static const secondary = Color(0xFF0369A1);

  /// Variante clara del secundario.
  static const secondaryLight = Color(0xFFE0F2FE);

  /// Variante oscura del secundario.
  static const secondaryDark = Color(0xFF0C4A6E);

  /// Contenido sobre fondos [primary] o [secondary].
  static const onAccent = Color(0xFFFFFFFF);

  /// Fondo general de las pantallas.
  static const background = Color(0xFFF8FAFC);

  /// Superficie de tarjetas, inputs y diálogos.
  static const surface = Color(0xFFFFFFFF);

  /// Bordes decorativos de tarjetas y divisores.
  static const border = Color(0xFFE2E8F0);

  /// Borde de controles interactivos (contraste mínimo 3:1).
  static const inputBorder = Color(0xFF64748B);

  /// Texto principal.
  static const textPrimary = Color(0xFF0F172A);

  /// Texto secundario, hints e íconos.
  static const textSecondary = Color(0xFF475569);

  /// Fondo de controles deshabilitados.
  static const disabledBackground = Color(0xFFE2E8F0);

  /// Contenido de controles deshabilitados.
  static const disabledForeground = Color(0xFF64748B);

  /// Indicador de stock óptimo.
  static const stockOptimal = Color(0xFF16A34A);

  /// Fondo de stock óptimo.
  static const stockOptimalBackground = Color(0xFFDCFCE7);

  /// Texto sobre [stockOptimalBackground] (contraste AA).
  static const stockOptimalText = Color(0xFF166534);

  /// Indicador de stock bajo.
  static const stockLow = Color(0xFFD97706);

  /// Fondo de stock bajo.
  static const stockLowBackground = Color(0xFFFEF3C7);

  /// Texto sobre [stockLowBackground] (contraste AA).
  static const stockLowText = Color(0xFF92400E);

  /// Indicador de producto agotado.
  static const stockOut = Color(0xFFDC2626);

  /// Fondo de producto agotado.
  static const stockOutBackground = Color(0xFFFEE2E2);

  /// Texto sobre [stockOutBackground] (contraste AA).
  static const stockOutText = Color(0xFF991B1B);

  /// Errores de validación y acciones destructivas.
  static const Color error = stockOut;

  /// Fondo de mensajes de error.
  static const Color errorBackground = stockOutBackground;

  /// Texto sobre [errorBackground].
  static const Color onErrorBackground = stockOutText;
}
