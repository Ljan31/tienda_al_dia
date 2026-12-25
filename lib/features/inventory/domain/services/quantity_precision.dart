abstract final class QuantityPrecision {
  static const maxInputFractionDigits = 3;
  static const _storageScale = 1000000.0;

  /// Elimina el ruido binario de los `double` (0.1 + 0.2) al guardar stock.
  static double normalize(double value) =>
      (value * _storageScale).roundToDouble() / _storageScale;

  static String format(double value) {
    final normalized = normalize(value);
    return normalized == normalized.truncateToDouble()
        ? normalized.toStringAsFixed(0)
        : normalized.toString();
  }
}
