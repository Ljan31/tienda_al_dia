import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/inventory/data/datasources/inventory_local_datasource.dart';
import 'package:tienda_al_dia/features/inventory/data/models/stock_movement_model.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/inventory_unit.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/product_stock_info.dart';
import 'package:tienda_al_dia/features/inventory/domain/failures/inventory_failure.dart';
import 'package:tienda_al_dia/features/inventory/domain/repositories/inventory_repository.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  InventoryRepositoryImpl(
    this._datasource, {
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  final InventoryLocalDatasource _datasource;
  final DateTime Function() _now;

  @override
  Future<Either<InventoryFailure, List<InventoryUnit>>> getUnits() =>
      _guard(() async {
        final rows = await _datasource.getUnits();
        return right(
          rows.map((r) => r.toInventoryUnit()).toList(growable: false),
        );
      });

  @override
  Future<Either<InventoryFailure, InventoryUnit>> getUnitById(String id) =>
      _guard(() async {
        final row = await _datasource.findUnit(id);
        return row == null
            ? left(const InventoryUnitNotFoundFailure())
            : right(row.toInventoryUnit());
      });

  @override
  Future<Either<InventoryFailure, ProductStockInfo>> getStockInfo(
    String productId,
  ) => _guard(() => _load(productId));

  @override
  Future<Either<InventoryFailure, ProductStockInfo>> updateStock({
    required String productId,
    required double newStock,
  }) => _guard(() async {
    if (!newStock.isFinite || newStock < 0) {
      return left(
        const InvalidQuantityFailure('El stock resultante no es válido.'),
      );
    }
    final affected = await _datasource.updateStock(
      productId: productId,
      newStock: newStock,
      now: _now(),
    );
    if (affected == 0) return left(const InventoryProductNotFoundFailure());
    return _load(productId);
  });

  @override
  Future<Either<InventoryFailure, T>> atomically<T>(
    Future<Either<InventoryFailure, T>> Function() action,
  ) => _guard(
    () => _datasource.transaction(() async {
      final result = await action();
      // Un Left revierte cualquier escritura previa de la transacción.
      return result.fold(
        (failure) => throw _Rollback(failure),
        (value) => right<InventoryFailure, T>(value),
      );
    }),
  );

  Future<Either<InventoryFailure, ProductStockInfo>> _load(
    String productId,
  ) async {
    final StockMovementModel? model = await _datasource.findStockInfo(
      productId,
    );
    return model == null
        ? left(const InventoryProductNotFoundFailure())
        : right(model.toEntity());
  }

  Future<Either<InventoryFailure, T>> _guard<T>(
    Future<Either<InventoryFailure, T>> Function() action,
  ) async {
    try {
      return await action();
    } on _Rollback catch (rollback) {
      return left(rollback.failure);
    } on Exception {
      return left(const InventoryStorageFailure());
    }
  }
}

class _Rollback implements Exception {
  const _Rollback(this.failure);

  final InventoryFailure failure;
}
