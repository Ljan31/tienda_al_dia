import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/purchases/domain/failures/purchases_failure.dart';

class CalculatePurchaseUnitCost {
  const CalculatePurchaseUnitCost();

  /// Sin redondeo: Sales redondea una sola vez al valorar cada línea.
  Either<PurchasesFailure, double> call({
    required double totalPackageCost,
    required double totalBaseQuantity,
  }) {
    if (!totalBaseQuantity.isFinite || totalBaseQuantity <= 0) {
      return left(
        const PurchaseQuantityFailure('La cantidad total no es válida.'),
      );
    }
    final unitCost = totalPackageCost / totalBaseQuantity;
    return unitCost.isFinite && unitCost > 0
        ? right(unitCost)
        : left(const PurchaseCostFailure());
  }
}
