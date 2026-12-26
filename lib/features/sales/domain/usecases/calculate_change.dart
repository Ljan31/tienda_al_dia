import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/payment_method.dart';
import 'package:tienda_al_dia/features/sales/domain/failures/sales_failure.dart';
import 'package:tienda_al_dia/features/sales/domain/services/sale_money.dart';

class CalculateChange {
  const CalculateChange();

  /// Devuelve el vuelto en efectivo, o `null` si el método no genera vuelto.
  Either<SalesFailure, double?> call({
    required PaymentMethod method,
    required double total,
    double? amountReceived,
  }) {
    if (method != PaymentMethod.cash) return right(null);
    if (amountReceived == null ||
        !amountReceived.isFinite ||
        amountReceived < 0) {
      return left(const InsufficientPaymentFailure());
    }
    final change = SaleMoney.difference(amountReceived, total);
    return change < 0
        ? left(const InsufficientPaymentFailure())
        : right(change);
  }
}
