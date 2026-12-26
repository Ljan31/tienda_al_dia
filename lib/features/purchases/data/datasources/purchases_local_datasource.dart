import 'package:drift/drift.dart';
import 'package:tienda_al_dia/core/database/app_database.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/purchases_query.dart';

typedef PurchaseWithUser = ({PurchaseRow purchase, String userName});

typedef PurchaseItemDetail = ({
  PurchaseItemRow item,
  String productName,
  String baseUnit,
});

typedef SupplierTotals = ({String supplier, int count, double total});

class PurchasesLocalDatasource {
  PurchasesLocalDatasource(this._db);

  final AppDatabase _db;

  Future<T> transaction<T>(Future<T> Function() action) =>
      _db.transaction(action);

  Future<void> insertPurchase(PurchasesTableCompanion purchase) =>
      _db.into(_db.purchasesTable).insert(purchase);

  Future<void> insertItem(PurchaseItemsTableCompanion item) =>
      _db.into(_db.purchaseItemsTable).insert(item);

  Future<int> updatePurchasePrice(
    String productId,
    double unitCost,
    DateTime now,
  ) => (_db.update(_db.productsTable)..where((p) => p.id.equals(productId)))
      .write(
        ProductsTableCompanion(
          purchasePrice: Value(unitCost),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );

  Future<List<PurchaseWithUser>> findPurchases({
    String? id,
    PurchasesQuery? query,
  }) async {
    final purchases = _db.purchasesTable;
    final users = _db.usersTable;
    final select = _db.select(purchases).join([
      innerJoin(users, users.id.equalsExp(purchases.userId)),
    ]);

    if (id != null) select.where(purchases.id.equals(id));
    if (query != null) {
      final from = query.from;
      final to = query.to;
      final supplier = query.supplier?.trim();
      if (from != null) {
        select.where(purchases.createdAt.isBiggerOrEqualValue(from));
      }
      if (to != null) {
        select.where(purchases.createdAt.isSmallerThanValue(to));
      }
      if (supplier != null && supplier.isNotEmpty) {
        select.where(purchases.supplierName.like('%$supplier%'));
      }
      select
        ..orderBy([
          OrderingTerm.desc(purchases.createdAt),
          OrderingTerm.desc(purchases.id),
        ])
        ..limit(query.limit, offset: query.offset);
    }

    final rows = await select.get();
    return [
      for (final row in rows)
        (
          purchase: row.readTable(purchases),
          userName: row.readTable(users).name,
        ),
    ];
  }

  Future<List<PurchaseItemDetail>> findItems(List<String> purchaseIds) async {
    final items = _db.purchaseItemsTable;
    final products = _db.productsTable;
    final units = _db.unitsTable;
    final query = _db.select(items).join([
      innerJoin(products, products.id.equalsExp(items.productId)),
      innerJoin(units, units.id.equalsExp(products.baseUnitId)),
    ])..where(items.purchaseId.isIn(purchaseIds));

    final rows = await query.get();
    return [
      for (final row in rows)
        (
          item: row.readTable(items),
          productName: row.readTable(products).name,
          baseUnit: row.readTable(units).abbreviation,
        ),
    ];
  }

  Future<List<SupplierTotals>> totalsBySupplier(
    DateTime from,
    DateTime to,
  ) async {
    final purchases = _db.purchasesTable;
    final count = purchases.id.count();
    final total = purchases.totalCost.sum();
    final query = _db.selectOnly(purchases)
      ..addColumns([purchases.supplierName, count, total])
      ..where(
        purchases.createdAt.isBiggerOrEqualValue(from) &
            purchases.createdAt.isSmallerThanValue(to),
      )
      ..groupBy([purchases.supplierName]);

    final rows = await query.get();
    return [
      for (final row in rows)
        (
          supplier: row.read(purchases.supplierName) ?? '',
          count: row.read(count)!,
          total: row.read(total)!,
        ),
    ];
  }
}
