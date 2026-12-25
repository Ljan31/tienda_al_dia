import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/inventory/domain/either_chain.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/product_stock_info.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/stock_movement.dart';
import 'package:tienda_al_dia/features/inventory/domain/failures/inventory_failure.dart';
import 'package:tienda_al_dia/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:tienda_al_dia/features/inventory/domain/usecases/calculate_stock_after_entry.dart';
import 'package:tienda_al_dia/features/inventory/domain/usecases/calculate_stock_after_exit.dart';

/// Contrato para Compras y Ventas: valida, calcula y persiste el movimiento
/// de forma atómica. Si se invoca dentro de su transacción, se une a ella.
class ApplyStockMovement {
  const ApplyStockMovement(this._repository, this._entry, this._exit);

  final InventoryRepository _repository;
  final CalculateStockAfterEntry _entry;
  final CalculateStockAfterExit _exit;

  Future<Either<InventoryFailure, ProductStockInfo>> call(
    StockMovement movement,
  ) {
    return _repository.atomically(
      () => _repository
          .getStockInfo(movement.productId)
          .andThen((info) {
            final newStock = switch (movement.type) {
              StockMovementType.entry => _entry(
                currentStock: info.stock,
                quantity: movement.quantity,
                baseUnit: info.baseUnit,
              ),
              StockMovementType.exit => _exit(
                currentStock: info.stock,
                quantity: movement.quantity,
                baseUnit: info.baseUnit,
              ),
            };
            return newStock.andThenAsync(
              (value) => _repository.updateStock(
                productId: info.productId,
                newStock: value,
              ),
            );
          }),
    );
  }
}
