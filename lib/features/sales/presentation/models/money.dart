import 'package:tienda_al_dia/features/sales/domain/services/sale_money.dart';

/// Vista de [SaleMoney], para que el POS y el registro redondeen igual.
abstract final class Money {
  static double round(double amount) => SaleMoney.round(amount);

  static double subtotal(double unitPrice, double quantity) =>
      SaleMoney.subtotal(unitPrice, quantity);

  static double sum(Iterable<double> amounts) => SaleMoney.sum(amounts);

  /// Negativo cuando el monto recibido no alcanza.
  static double change({required double total, required double received}) =>
      SaleMoney.difference(received, total);
}
