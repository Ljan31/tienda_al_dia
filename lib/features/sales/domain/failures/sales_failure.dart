import 'package:tienda_al_dia/core/errors/failure.dart';

sealed class SalesFailure extends Failure {
  const SalesFailure(super.message);
}

final class SaleUnauthorizedFailure extends SalesFailure {
  const SaleUnauthorizedFailure()
    : super('No tienes permiso o tu sesión ya no es válida.');
}

final class EmptySaleFailure extends SalesFailure {
  const EmptySaleFailure() : super('La venta no tiene productos.');
}

final class SaleProductNotFoundFailure extends SalesFailure {
  const SaleProductNotFoundFailure(this.productId)
    : super('Un producto del carrito ya no existe.');

  final String productId;
}

final class InactiveSaleProductFailure extends SalesFailure {
  const InactiveSaleProductFailure(this.productId, String name)
    : super('"$name" ya no está disponible.');

  final String productId;
}

final class SaleQuantityFailure extends SalesFailure {
  const SaleQuantityFailure(super.message);
}

final class SaleStockFailure extends SalesFailure {
  const SaleStockFailure(super.message);
}

final class SalePriceChangedFailure extends SalesFailure {
  const SalePriceChangedFailure(this.productId, String name)
    : super('El precio de "$name" cambió. Revisa el carrito.');

  final String productId;
}

final class InsufficientPaymentFailure extends SalesFailure {
  const InsufficientPaymentFailure()
    : super('El monto recibido no cubre el total.');
}

final class SaleNotFoundFailure extends SalesFailure {
  const SaleNotFoundFailure() : super('La venta no existe.');
}

final class InvalidSalesQueryFailure extends SalesFailure {
  const InvalidSalesQueryFailure() : super('El filtro de ventas no es válido.');
}

final class SaleStorageFailure extends SalesFailure {
  const SaleStorageFailure()
    : super('No se pudo acceder a los datos locales. Intenta de nuevo.');
}
