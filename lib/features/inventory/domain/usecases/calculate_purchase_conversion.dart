import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/inventory_unit.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/purchase_conversion.dart';
import 'package:tienda_al_dia/features/inventory/domain/failures/inventory_failure.dart';
import 'package:tienda_al_dia/features/inventory/domain/usecases/calculate_base_quantity.dart';

class CalculatePurchaseConversion {
  const CalculatePurchaseConversion(this._calculateBaseQuantity);

  final CalculateBaseQuantity _calculateBaseQuantity;

  Either<InventoryFailure, PurchaseConversion> call({
    required double packagesQuantity,
    required double conversionFactor,
    required InventoryUnit purchaseUnit,
    required InventoryUnit baseUnit,
  }) {
    if (purchaseUnit.id == baseUnit.id && conversionFactor != 1) {
      return left(
        const InvalidConversionFactorFailure(
          'Si la unidad de compra es la unidad base, el factor debe ser 1.',
        ),
      );
    }
    return _calculateBaseQuantity(
      packagesQuantity: packagesQuantity,
      conversionFactor: conversionFactor,
      purchaseUnit: purchaseUnit,
      baseUnit: baseUnit,
    ).map(
      (totalBaseQuantity) => PurchaseConversion(
        packagesQuantity: packagesQuantity,
        conversionFactor: conversionFactor,
        totalBaseQuantity: totalBaseQuantity,
        purchaseUnit: purchaseUnit,
        baseUnit: baseUnit,
      ),
    );
  }
}
