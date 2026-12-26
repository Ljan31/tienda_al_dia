import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/daily_purchases_summary.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/purchase.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/purchase_line.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/purchases_query.dart';
import 'package:tienda_al_dia/features/purchases/domain/failures/purchases_failure.dart';

abstract interface class PurchasesRepository {
  /// Ejecuta [action] en una transacción; un `Left` revierte todo.
  Future<Either<PurchasesFailure, T>> atomically<T>(
    Future<Either<PurchasesFailure, T>> Function() action,
  );

  /// Guarda cabecera y detalles y devuelve el id de la compra.
  Future<Either<PurchasesFailure, String>> save({
    required String userId,
    required double totalCost,
    required List<PurchaseLine> lines,
    String? supplierName,
  });

  /// Solo escribe `purchasePrice`, `updatedAt` e `isSynced`.
  Future<Either<PurchasesFailure, Unit>> updatePurchasePrice(
    String productId,
    double unitCost,
  );

  Future<Either<PurchasesFailure, Purchase>> getById(String id);

  Future<Either<PurchasesFailure, List<Purchase>>> getHistory(
    PurchasesQuery query,
  );

  Future<Either<PurchasesFailure, DailyPurchasesSummary>> getDailySummary(
    DateTime day,
  );
}
