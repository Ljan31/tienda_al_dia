import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/inventory_unit.dart';
import 'package:tienda_al_dia/features/inventory/domain/failures/inventory_failure.dart';
import 'package:tienda_al_dia/features/inventory/domain/services/quantity_precision.dart';
import 'package:tienda_al_dia/features/inventory/domain/services/quantity_validator.dart';

class CheckStockAvailability {
  const CheckStockAvailability(this._validator);

  final QuantityValidator _validator;

  Either<InventoryFailure, Unit> call({
    required double currentStock,
    required double requestedQuantity,
    required InventoryUnit baseUnit,
  }) {
    return _validator
        .validateStock(currentStock)
        .flatMap(
          (_) => _validator.validate(
            requestedQuantity,
            baseUnit,
            requirePositive: true,
          ),
        )
        .flatMap(
          (requested) =>
              QuantityPrecision.normalize(requested) >
                  QuantityPrecision.normalize(currentStock)
              ? left<InventoryFailure, Unit>(
                  InsufficientStockFailure(
                    available: currentStock,
                    requested: requested,
                    unitAbbreviation: baseUnit.abbreviation,
                  ),
                )
              : right<InventoryFailure, Unit>(unit),
        );
  }
}
