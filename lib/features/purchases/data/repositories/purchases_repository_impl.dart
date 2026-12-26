import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/core/database/app_database.dart';
import 'package:tienda_al_dia/features/purchases/data/datasources/purchases_local_datasource.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/daily_purchases_summary.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/purchase.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/purchase_line.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/purchases_query.dart';
import 'package:tienda_al_dia/features/purchases/domain/failures/purchases_failure.dart';
import 'package:tienda_al_dia/features/purchases/domain/repositories/purchases_repository.dart';
import 'package:tienda_al_dia/features/sales/domain/services/sale_money.dart';
import 'package:uuid/uuid.dart';

class PurchasesRepositoryImpl implements PurchasesRepository {
  PurchasesRepositoryImpl(this._datasource, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final PurchasesLocalDatasource _datasource;
  final DateTime Function() _now;
  static const _uuid = Uuid();

  @override
  Future<Either<PurchasesFailure, T>> atomically<T>(
    Future<Either<PurchasesFailure, T>> Function() action,
  ) => _guard(
    () => _datasource.transaction(() async {
      final result = await action();
      return result.fold(
        (failure) => throw _Rollback(failure),
        (value) => right<PurchasesFailure, T>(value),
      );
    }),
  );

  @override
  Future<Either<PurchasesFailure, String>> save({
    required String userId,
    required double totalCost,
    required List<PurchaseLine> lines,
    String? supplierName,
  }) => _guard(() async {
    final id = _uuid.v4();
    final now = _now();
    await _datasource.insertPurchase(
      PurchasesTableCompanion.insert(
        id: Value(id),
        userId: userId,
        supplierName: Value(supplierName),
        totalCost: totalCost,
        createdAt: Value(now),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
    for (final line in lines) {
      await _datasource.insertItem(
        PurchaseItemsTableCompanion.insert(
          purchaseId: id,
          productId: line.productId,
          purchaseUnitName: line.purchaseUnit.name,
          packagesQuantity: line.packagesQuantity,
          conversionFactor: line.conversionFactor,
          totalBaseQuantity: line.totalBaseQuantity,
          totalPackageCost: line.totalPackageCost,
          calculatedUnitCost: line.unitCost,
          createdAt: Value(now),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
    }
    return right(id);
  });

  @override
  Future<Either<PurchasesFailure, Unit>> updatePurchasePrice(
    String productId,
    double unitCost,
  ) => _guard(() async {
    final affected = await _datasource.updatePurchasePrice(
      productId,
      unitCost,
      _now(),
    );
    return affected == 1
        ? right(unit)
        : left(const PurchaseProductFailure('Un producto ya no existe.'));
  });

  @override
  Future<Either<PurchasesFailure, Purchase>> getById(String id) =>
      _guard(() async {
        final rows = await _datasource.findPurchases(id: id);
        if (rows.isEmpty) return left(const PurchaseNotFoundFailure());
        return right((await _withItems(rows)).single);
      });

  @override
  Future<Either<PurchasesFailure, List<Purchase>>> getHistory(
    PurchasesQuery query,
  ) => _guard(
    () async =>
        right(await _withItems(await _datasource.findPurchases(query: query))),
  );

  @override
  Future<Either<PurchasesFailure, DailyPurchasesSummary>> getDailySummary(
    DateTime day,
  ) => _guard(() async {
    final start = DateTime(day.year, day.month, day.day);
    final totals = await _datasource.totalsBySupplier(
      start,
      DateTime(day.year, day.month, day.day + 1),
    );
    return right(
      DailyPurchasesSummary(
        day: start,
        purchasesCount: totals.fold(0, (count, row) => count + row.count),
        totalCost: SaleMoney.sum(totals.map((row) => row.total)),
        totalsBySupplier: {
          for (final row in totals) row.supplier: SaleMoney.round(row.total),
        },
      ),
    );
  });

  Future<List<Purchase>> _withItems(List<PurchaseWithUser> rows) async {
    final items = await _datasource.findItems([
      for (final row in rows) row.purchase.id,
    ]);
    return [
      for (final (:purchase, :userName) in rows)
        Purchase(
          id: purchase.id,
          userId: purchase.userId,
          userName: userName,
          supplierName: purchase.supplierName,
          createdAt: purchase.createdAt,
          totalCost: purchase.totalCost,
          items: [
            for (final (:item, :productName, :baseUnit) in items)
              if (item.purchaseId == purchase.id)
                PurchaseItem(
                  id: item.id,
                  productId: item.productId,
                  productName: productName,
                  baseUnitAbbreviation: baseUnit,
                  purchaseUnitName: item.purchaseUnitName,
                  packagesQuantity: item.packagesQuantity,
                  conversionFactor: item.conversionFactor,
                  totalBaseQuantity: item.totalBaseQuantity,
                  totalPackageCost: item.totalPackageCost,
                  calculatedUnitCost: item.calculatedUnitCost,
                ),
          ],
        ),
    ];
  }

  Future<Either<PurchasesFailure, T>> _guard<T>(
    Future<Either<PurchasesFailure, T>> Function() action,
  ) async {
    try {
      return await action();
    } on _Rollback catch (rollback) {
      return left(rollback.failure);
    } on Exception {
      return left(const PurchaseStorageFailure());
    }
  }
}

class _Rollback implements Exception {
  const _Rollback(this.failure);

  final PurchasesFailure failure;
}
