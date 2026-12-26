import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/daily_sales_summary.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/payment_method.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/sale.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/sale_item.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/sales_query.dart';
import 'package:tienda_al_dia/features/sales/domain/failures/sales_failure.dart';

abstract interface class SalesRepository {
  /// Ejecuta [action] en una transacción; un `Left` revierte todo.
  Future<Either<SalesFailure, T>> atomically<T>(
    Future<Either<SalesFailure, T>> Function() action,
  );

  Future<Either<SalesFailure, Sale>> save({
    required String userId,
    required PaymentMethod paymentMethod,
    required double totalAmount,
    required double totalProfit,
    required List<SaleItem> items,
  });

  Future<Either<SalesFailure, Sale>> getById(String id);

  Future<Either<SalesFailure, List<Sale>>> getHistory(SalesQuery query);

  Future<Either<SalesFailure, DailySalesSummary>> getDailySummary(DateTime day);
}
