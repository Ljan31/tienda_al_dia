import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/inventory_unit.dart';
import 'package:tienda_al_dia/features/inventory/domain/failures/inventory_failure.dart';
import 'package:tienda_al_dia/features/inventory/domain/services/quantity_precision.dart';
import 'package:tienda_al_dia/features/inventory/domain/usecases/check_stock_availability.dart';

class CalculateStockAfterExit {
  const CalculateStockAfterExit(this._checkAvailability);

  final CheckStockAvailability _checkAvailability;

  Either<InventoryFailure, double> call({
    required double currentStock,
    required double quantity,
    required InventoryUnit baseUnit,
  }) {
    return _checkAvailability(
      currentStock: currentStock,
      requestedQuantity: quantity,
      baseUnit: baseUnit,
    ).map((_) => QuantityPrecision.normalize(currentStock - quantity));
  }
}
