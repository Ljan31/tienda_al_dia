/// Política monetaria única: las sumas se hacen en centavos enteros, las
/// cantidades en milésimas y se redondea (mitad hacia arriba) una sola vez por
/// línea. La base de datos guarda el resultado como `REAL`.
abstract final class SaleMoney {
  static int toCents(double amount) => (amount * 100 + 1e-7).round();

  static double round(double amount) => toCents(amount) / 100;

  static double subtotal(double unitPrice, double quantity) =>
      (toCents(unitPrice) * (quantity * 1000).round() + 500) ~/ 1000 / 100;

  static double sum(Iterable<double> amounts) =>
      amounts.fold(0, (cents, amount) => cents + toCents(amount)) / 100;

  /// [unitCost] no se redondea antes de multiplicar: una compra puede dejar
  /// costos como 33.333333.
  static double profit({
    required double subtotal,
    required double unitCost,
    required double quantity,
  }) {
    final cost = (unitCost * (quantity * 1000).round() / 10 + 1e-7).round();
    return (toCents(subtotal) - cost) / 100;
  }

  static double difference(double a, double b) =>
      (toCents(a) - toCents(b)) / 100;
}
