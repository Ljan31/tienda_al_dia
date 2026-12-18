abstract final class ProductFieldValidators {
  static const maxNameLength = 80;

  static String normalizeName(String raw) =>
      raw.trim().replaceAll(RegExp(r'\s+'), ' ');

  static double roundMoney(double value) => (value * 100).roundToDouble() / 100;

  static double? parseNumber(String? raw) {
    final value = double.tryParse((raw ?? '').trim().replaceAll(',', '.'));
    return value != null && value.isFinite ? value : null;
  }

  static String? nameError(String raw) {
    final value = normalizeName(raw);
    if (value.isEmpty) return 'El nombre es obligatorio.';
    if (value.length > maxNameLength) {
      return 'El nombre admite hasta $maxNameLength caracteres.';
    }
    return null;
  }

  static String? salePriceError(double value) {
    if (!value.isFinite || value <= 0) {
      return 'El precio de venta debe ser mayor que cero.';
    }
    return null;
  }

  static String? minStockError(double value, {required bool allowDecimals}) {
    if (!value.isFinite || value < 0) {
      return 'El stock mínimo no puede ser negativo.';
    }
    if (!allowDecimals && value != value.truncateToDouble()) {
      return 'Esta unidad solo admite cantidades enteras.';
    }
    return null;
  }

  static String? name(String? raw) => nameError(raw ?? '');

  static String? salePrice(String? raw) {
    final value = parseNumber(raw);
    return value == null ? 'Ingresa un precio válido.' : salePriceError(value);
  }

  static String? minStock(String? raw, {required bool allowDecimals}) {
    final value = parseNumber(raw);
    return value == null
        ? 'Ingresa una cantidad válida.'
        : minStockError(value, allowDecimals: allowDecimals);
  }

  static String? selection(String? value, String message) =>
      value == null || value.trim().isEmpty ? message : null;
}
