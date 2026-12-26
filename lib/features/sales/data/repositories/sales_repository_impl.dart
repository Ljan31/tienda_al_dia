import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/core/database/app_database.dart';
import 'package:tienda_al_dia/features/sales/data/datasources/sales_local_datasource.dart';
import 'package:tienda_al_dia/features/sales/data/models/sale_mapper.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/daily_sales_summary.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/payment_method.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/sale.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/sale_item.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/sales_query.dart';
import 'package:tienda_al_dia/features/sales/domain/failures/sales_failure.dart';
import 'package:tienda_al_dia/features/sales/domain/repositories/sales_repository.dart';
import 'package:tienda_al_dia/features/sales/domain/services/sale_money.dart';
import 'package:uuid/uuid.dart';

class SalesRepositoryImpl implements SalesRepository {
  SalesRepositoryImpl(this._datasource, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final SalesLocalDatasource _datasource;
  final DateTime Function() _now;
  static const _uuid = Uuid();

  @override
  Future<Either<SalesFailure, T>> atomically<T>(
    Future<Either<SalesFailure, T>> Function() action,
  ) => _guard(
    () => _datasource.transaction(() async {
      final result = await action();
      return result.fold(
        (failure) => throw _Rollback(failure),
        (value) => right<SalesFailure, T>(value),
      );
    }),
  );

  @override
  Future<Either<SalesFailure, Sale>> save({
    required String userId,
    required PaymentMethod paymentMethod,
    required double totalAmount,
    required double totalProfit,
    required List<SaleItem> items,
  }) => _guard(() async {
    final id = _uuid.v4();
    final now = _now();
    await _datasource.insertSale(
      SalesTableCompanion.insert(
        id: Value(id),
        userId: userId,
        totalAmount: totalAmount,
        totalProfit: totalProfit,
        paymentMethod: Value(paymentMethod.code),
        createdAt: Value(now),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
    await _datasource.insertItems([
      for (final item in items)
        SaleItemsTableCompanion.insert(
          saleId: id,
          productId: item.productId,
          quantity: item.quantity,
          unitPrice: item.unitPrice,
          unitCost: item.unitCost,
          subtotal: item.subtotal,
          createdAt: Value(now),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
    ]);
    return right(
      Sale(
        id: id,
        userId: userId,
        createdAt: now,
        totalAmount: totalAmount,
        totalProfit: totalProfit,
        paymentMethod: paymentMethod,
        items: items,
      ),
    );
  });

  @override
  Future<Either<SalesFailure, Sale>> getById(String id) => _guard(() async {
    final row = await _datasource.findSale(id);
    if (row == null) return left(const SaleNotFoundFailure());
    return right(row.toEntity(await _datasource.findItems([id])));
  });

  @override
  Future<Either<SalesFailure, List<Sale>>> getHistory(SalesQuery query) =>
      _guard(() async {
        final rows = await _datasource.findSales(query);
        final items = await _datasource.findItems([
          for (final row in rows) row.id,
        ]);
        return right([
          for (final row in rows)
            row.toEntity(items.where((i) => i.item.saleId == row.id)),
        ]);
      });

  @override
  Future<Either<SalesFailure, DailySalesSummary>> getDailySummary(
    DateTime day,
  ) => _guard(() async {
    final start = DateTime(day.year, day.month, day.day);
    final end = DateTime(day.year, day.month, day.day + 1);
    final totals = await _datasource.totalsByMethod(start, end);
    final byMethod = {for (final method in PaymentMethod.values) method: 0.0};
    for (final row in totals) {
      byMethod[PaymentMethod.fromCode(row.method)] = SaleMoney.round(row.total);
    }
    return right(
      DailySalesSummary(
        day: start,
        salesCount: totals.fold(0, (count, row) => count + row.count),
        totalAmount: SaleMoney.sum(totals.map((row) => row.total)),
        totalProfit: SaleMoney.sum(totals.map((row) => row.profit)),
        totalsByMethod: byMethod,
      ),
    );
  });

  Future<Either<SalesFailure, T>> _guard<T>(
    Future<Either<SalesFailure, T>> Function() action,
  ) async {
    try {
      return await action();
    } on _Rollback catch (rollback) {
      return left(rollback.failure);
    } on Exception {
      return left(const SaleStorageFailure());
    }
  }
}

class _Rollback implements Exception {
  const _Rollback(this.failure);

  final SalesFailure failure;
}
