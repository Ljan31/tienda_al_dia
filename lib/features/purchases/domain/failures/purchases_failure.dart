import 'package:tienda_al_dia/core/errors/failure.dart';

sealed class PurchasesFailure extends Failure {
  const PurchasesFailure(super.message);
}

final class PurchaseUnauthorizedFailure extends PurchasesFailure {
  const PurchaseUnauthorizedFailure()
    : super('No tienes permiso o tu sesión ya no es válida.');
}

final class EmptyPurchaseFailure extends PurchasesFailure {
  const EmptyPurchaseFailure() : super('Agrega al menos un producto.');
}

final class PurchaseProductFailure extends PurchasesFailure {
  const PurchaseProductFailure(super.message);
}

final class PurchaseQuantityFailure extends PurchasesFailure {
  const PurchaseQuantityFailure(super.message);
}

final class PurchaseUnitFailure extends PurchasesFailure {
  const PurchaseUnitFailure(super.message);
}

final class PurchaseCostFailure extends PurchasesFailure {
  const PurchaseCostFailure() : super('El costo debe ser mayor que cero.');
}

final class PurchaseNotFoundFailure extends PurchasesFailure {
  const PurchaseNotFoundFailure() : super('La compra no existe.');
}

final class InvalidPurchasesQueryFailure extends PurchasesFailure {
  const InvalidPurchasesQueryFailure()
    : super('El filtro de compras no es válido.');
}

final class PurchaseStorageFailure extends PurchasesFailure {
  const PurchaseStorageFailure()
    : super('No se pudo acceder a los datos locales. Intenta de nuevo.');
}
