import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/inventory_unit.dart';
import 'package:tienda_al_dia/features/inventory/domain/failures/inventory_failure.dart';
import 'package:tienda_al_dia/features/inventory/domain/services/quantity_precision.dart';
import 'package:tienda_al_dia/features/inventory/domain/services/quantity_validator.dart';

class CalculateBaseQuantity {
  const CalculateBaseQuantity(this._validator);

  final QuantityValidator _validator;

  Either<InventoryFailure, double> call({
    required double packagesQuantity,
    required double conversionFactor,
    required InventoryUnit purchaseUnit,
    required InventoryUnit baseUnit,
  }) {
    return _validator
        .validate(packagesQuantity, purchaseUnit, requirePositive: true)
        .flatMap((_) => _validateFactor(conversionFactor))
        .flatMap((_) {
          final total = QuantityPrecision.normalize(
            packagesQuantity * conversionFactor,
          );
          if (!total.isFinite || total <= 0) {
            return left<InventoryFailure, double>(
              const InvalidQuantityFailure(
                'La cantidad resultante debe ser positiva y finita.',
              ),
            );
          }
          if (baseUnit.isDiscrete && total != total.truncateToDouble()) {
            return left<InventoryFailure, double>(
              InvalidQuantityFailure(
                'El resultado debe ser entero en ${baseUnit.name} '
                '(${baseUnit.abbreviation}). Revisa el factor de conversión.',
              ),
            );
          }
          return right<InventoryFailure, double>(total);
        });
  }

  Either<InventoryFailure, double> _validateFactor(double factor) =>
      factor.isFinite && factor > 0
      ? right(factor)
      : left(
          const InvalidConversionFactorFailure(
            'El factor de conversión debe ser mayor que cero.',
          ),
        );
}
