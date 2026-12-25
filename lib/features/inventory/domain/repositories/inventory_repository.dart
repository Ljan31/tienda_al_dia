import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/inventory_unit.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/product_stock_info.dart';
import 'package:tienda_al_dia/features/inventory/domain/failures/inventory_failure.dart';

abstract interface class InventoryRepository {
  Future<Either<InventoryFailure, List<InventoryUnit>>> getUnits();

  Future<Either<InventoryFailure, InventoryUnit>> getUnitById(String id);

  Future<Either<InventoryFailure, ProductStockInfo>> getStockInfo(
    String productId,
  );

  /// Persiste el stock ya calculado en la unidad base. Actualiza `updatedAt` e
  /// `isSynced = false`. No contiene reglas de negocio.
  Future<Either<InventoryFailure, ProductStockInfo>> updateStock({
    required String productId,
    required double newStock,
  });

  /// Ejecuta [action] dentro de una transacción. Si ya hay una transacción
  /// activa (Compras o Ventas), se une a ella en lugar de abrir otra.
  Future<Either<InventoryFailure, T>> atomically<T>(
    Future<Either<InventoryFailure, T>> Function() action,
  );
}
