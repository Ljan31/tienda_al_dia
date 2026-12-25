import 'package:drift/drift.dart';
import 'package:tienda_al_dia/core/database/app_database.dart';
import 'package:tienda_al_dia/features/inventory/data/models/stock_movement_model.dart';

class InventoryLocalDatasource {
  InventoryLocalDatasource(this._db);

  final AppDatabase _db;

  Future<T> transaction<T>(Future<T> Function() action) =>
      _db.transaction(action);

  Future<List<UnitRow>> getUnits() {
    final u = _db.unitsTable;
    return (_db.select(u)..orderBy([(t) => OrderingTerm.asc(t.name)])).get();
  }

  Future<UnitRow?> findUnit(String id) {
    final u = _db.unitsTable;
    return (_db.select(u)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<StockMovementModel?> findStockInfo(String productId) async {
    final p = _db.productsTable;
    final product = await (_db.select(p)..where((t) => t.id.equals(productId)))
        .getSingleOrNull();
    if (product == null) return null;

    final baseUnit = await findUnit(product.baseUnitId);
    if (baseUnit == null) return null;

    final purchaseUnitId = product.defaultPurchaseUnitId;
    final purchaseUnit = purchaseUnitId == null
        ? null
        : await findUnit(purchaseUnitId);

    return StockMovementModel(
      product: product,
      baseUnit: baseUnit,
      purchaseUnit: purchaseUnit,
    );
  }

  Future<int> updateStock({
    required String productId,
    required double newStock,
    required DateTime now,
  }) {
    return (_db.update(_db.productsTable)
          ..where((t) => t.id.equals(productId)))
        .write(
      ProductsTableCompanion(
        stock: Value(newStock),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }
}
