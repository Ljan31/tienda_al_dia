import 'package:drift/drift.dart';
import 'package:tienda_al_dia/core/database/app_database.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/sales_query.dart';

typedef SaleItemWithName = ({SaleItemRow item, String productName});

typedef MethodTotals = ({
  String method,
  int count,
  double total,
  double profit,
});

class SalesLocalDatasource {
  SalesLocalDatasource(this._db);

  final AppDatabase _db;

  Future<T> transaction<T>(Future<T> Function() action) =>
      _db.transaction(action);

  Future<void> insertSale(SalesTableCompanion sale) =>
      _db.into(_db.salesTable).insert(sale);

  Future<void> insertItems(List<SaleItemsTableCompanion> items) =>
      _db.batch((batch) => batch.insertAll(_db.saleItemsTable, items));

  Future<SaleRow?> findSale(String id) => (_db.select(
    _db.salesTable,
  )..where((s) => s.id.equals(id))).getSingleOrNull();

  Future<List<SaleRow>> findSales(SalesQuery query) {
    final select = _db.select(_db.salesTable);
    final from = query.from;
    final to = query.to;
    final method = query.paymentMethod;
    final userId = query.userId;

    if (from != null) {
      select.where((s) => s.createdAt.isBiggerOrEqualValue(from));
    }
    if (to != null) select.where((s) => s.createdAt.isSmallerThanValue(to));
    if (method != null) {
      select.where((s) => s.paymentMethod.equals(method.code));
    }
    if (userId != null) select.where((s) => s.userId.equals(userId));

    select
      ..orderBy([
        (s) => OrderingTerm.desc(s.createdAt),
        (s) => OrderingTerm.desc(s.id),
      ])
      ..limit(query.limit, offset: query.offset);
    return select.get();
  }

  Future<List<SaleItemWithName>> findItems(List<String> saleIds) async {
    final items = _db.saleItemsTable;
    final products = _db.productsTable;
    final query = _db.select(items).join([
      innerJoin(products, products.id.equalsExp(items.productId)),
    ])..where(items.saleId.isIn(saleIds));

    final rows = await query.get();
    return [
      for (final row in rows)
        (item: row.readTable(items), productName: row.readTable(products).name),
    ];
  }

  Future<List<MethodTotals>> totalsByMethod(DateTime from, DateTime to) async {
    final sales = _db.salesTable;
    final count = sales.id.count();
    final total = sales.totalAmount.sum();
    final profit = sales.totalProfit.sum();
    final query = _db.selectOnly(sales)
      ..addColumns([sales.paymentMethod, count, total, profit])
      ..where(
        sales.createdAt.isBiggerOrEqualValue(from) &
            sales.createdAt.isSmallerThanValue(to),
      )
      ..groupBy([sales.paymentMethod]);

    final rows = await query.get();
    return [
      for (final row in rows)
        (
          method: row.read(sales.paymentMethod)!,
          count: row.read(count)!,
          total: row.read(total)!,
          profit: row.read(profit)!,
        ),
    ];
  }
}
