import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/core/database/app_database.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/stock_movement.dart';
import 'package:tienda_al_dia/features/inventory/domain/services/quantity_precision.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/payment_method.dart';
import 'package:tienda_al_dia/features/sales/domain/services/sale_money.dart';
import 'package:tienda_al_dia/app/home/dashboard/domain/dashboard_entities.dart';
import 'package:tienda_al_dia/app/home/dashboard/domain/dashboard_repository.dart';

/// Consultas de solo lectura. Los importes y la ganancia salen de lo guardado
/// por Sales y Purchases; aquí solo se suman.
class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(this._db);

  static const _topLimit = 5;
  static const _movementLimit = 15;

  final AppDatabase _db;

  @override
  Stream<void> watchChanges() => _db.tableUpdates(
    TableUpdateQuery.onAllTables([
      _db.salesTable,
      _db.saleItemsTable,
      _db.purchasesTable,
      _db.purchaseItemsTable,
      _db.productsTable,
    ]),
  );

  @override
  Future<Either<DashboardFailure, DashboardReport>> getReport(
    DateRange range,
    TopSort sort,
  ) async {
    try {
      final report = await _db.transaction(
        () async => DashboardReport(
          range: range,
          sales: await _sales(range),
          purchases: await _purchases(range),
          topProducts: await _topProducts(range, sort),
          movements: await _movements(range),
        ),
      );
      return right(report);
    } on Exception {
      return left(const DashboardStorageFailure());
    }
  }

  Expression<bool> _within(Expression<DateTime> date, DateRange range) =>
      date.isBiggerOrEqualValue(range.from) & date.isSmallerThanValue(range.to);

  Future<SalesSummary> _sales(DateRange range) async {
    final sales = _db.salesTable;
    final count = sales.id.count();
    final total = sales.totalAmount.sum();
    final profit = sales.totalProfit.sum();
    final rows =
        await (_db.selectOnly(sales)
              ..addColumns([sales.paymentMethod, count, total, profit])
              ..where(_within(sales.createdAt, range))
              ..groupBy([sales.paymentMethod]))
            .get();

    final byMethod = {for (final method in PaymentMethod.values) method: 0.0};
    for (final row in rows) {
      byMethod[PaymentMethod.fromCode(row.read(sales.paymentMethod)!)] =
          SaleMoney.round(row.read(total)!);
    }
    return SalesSummary(
      count: rows.fold(0, (sum, row) => sum + row.read(count)!),
      total: SaleMoney.sum(rows.map((row) => row.read(total)!)),
      profit: SaleMoney.sum(rows.map((row) => row.read(profit)!)),
      byMethod: byMethod,
    );
  }

  Future<PurchasesSummary> _purchases(DateRange range) async {
    final purchases = _db.purchasesTable;
    final count = purchases.id.count();
    final total = purchases.totalCost.sum();
    final rows =
        await (_db.selectOnly(purchases)
              ..addColumns([purchases.supplierName, count, total])
              ..where(_within(purchases.createdAt, range))
              ..groupBy([purchases.supplierName]))
            .get();

    return PurchasesSummary(
      count: rows.fold(0, (sum, row) => sum + row.read(count)!),
      total: SaleMoney.sum(rows.map((row) => row.read(total)!)),
      bySupplier: {
        for (final row in rows)
          row.read(purchases.supplierName) ?? 'Sin proveedor': SaleMoney.round(
            row.read(total)!,
          ),
      },
    );
  }

  Future<List<TopProduct>> _topProducts(DateRange range, TopSort sort) async {
    final sales = _db.salesTable;
    final items = _db.saleItemsTable;
    final products = _db.productsTable;
    final units = _db.unitsTable;
    final quantity = items.quantity.sum();
    final amount = items.subtotal.sum();
    final count = items.id.count();

    final query =
        _db.selectOnly(items).join([
            innerJoin(sales, sales.id.equalsExp(items.saleId)),
            innerJoin(products, products.id.equalsExp(items.productId)),
            innerJoin(units, units.id.equalsExp(products.baseUnitId)),
          ])
          ..addColumns([
            products.id,
            products.name,
            units.abbreviation,
            quantity,
            amount,
            count,
          ])
          ..where(_within(sales.createdAt, range))
          ..groupBy([products.id])
          ..orderBy([
            OrderingTerm.desc(sort == TopSort.amount ? amount : quantity),
            OrderingTerm.asc(products.name),
          ])
          ..limit(_topLimit);

    final rows = await query.get();
    return [
      for (final row in rows)
        TopProduct(
          productId: row.read(products.id)!,
          name: row.read(products.name)!,
          unit: row.read(units.abbreviation)!,
          quantity: QuantityPrecision.normalize(row.read(quantity)!),
          amount: SaleMoney.round(row.read(amount)!),
          salesCount: row.read(count)!,
        ),
    ];
  }

  Future<List<MovementRecord>> _movements(DateRange range) async {
    final products = _db.productsTable;
    final units = _db.unitsTable;
    final sales = _db.salesTable;
    final sold = _db.saleItemsTable;
    final purchases = _db.purchasesTable;
    final bought = _db.purchaseItemsTable;

    final exits =
        await (_db.select(sold).join([
                innerJoin(sales, sales.id.equalsExp(sold.saleId)),
                innerJoin(products, products.id.equalsExp(sold.productId)),
                innerJoin(units, units.id.equalsExp(products.baseUnitId)),
              ])
              ..where(_within(sales.createdAt, range))
              ..orderBy([OrderingTerm.desc(sales.createdAt)])
              ..limit(_movementLimit))
            .get();
    final entries =
        await (_db.select(bought).join([
                innerJoin(purchases, purchases.id.equalsExp(bought.purchaseId)),
                innerJoin(products, products.id.equalsExp(bought.productId)),
                innerJoin(units, units.id.equalsExp(products.baseUnitId)),
              ])
              ..where(_within(purchases.createdAt, range))
              ..orderBy([OrderingTerm.desc(purchases.createdAt)])
              ..limit(_movementLimit))
            .get();

    final all = [
      for (final row in exits)
        MovementRecord(
          date: row.readTable(sales).createdAt,
          productName: row.readTable(products).name,
          unit: row.readTable(units).abbreviation,
          type: StockMovementType.exit,
          quantity: row.readTable(sold).quantity,
        ),
      for (final row in entries)
        MovementRecord(
          date: row.readTable(purchases).createdAt,
          productName: row.readTable(products).name,
          unit: row.readTable(units).abbreviation,
          type: StockMovementType.entry,
          quantity: row.readTable(bought).totalBaseQuantity,
        ),
    ]..sort((a, b) => b.date.compareTo(a.date));

    return all.take(_movementLimit).toList();
  }
}
