import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/inventory_unit.dart';
import 'package:tienda_al_dia/features/inventory/domain/failures/inventory_failure.dart';
import 'package:tienda_al_dia/features/inventory/domain/services/quantity_precision.dart';
import 'package:tienda_al_dia/features/inventory/domain/services/quantity_validator.dart';

class CalculateStockAfterEntry {
  const CalculateStockAfterEntry(this._validator);

  final QuantityValidator _validator;

  Either<InventoryFailure, double> call({
    required double currentStock,
    required double quantity,
    required InventoryUnit baseUnit,
  }) {
    return _validator
        .validateStock(currentStock)
        .flatMap(
          (_) => _validator.validate(quantity, baseUnit, requirePositive: true),
        )
        .map((entry) => QuantityPrecision.normalize(currentStock + entry));
  }
}
