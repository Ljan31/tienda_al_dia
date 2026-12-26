import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tienda_al_dia/core/database/database_provider.dart';
import 'package:tienda_al_dia/features/auth/presentation/providers/auth_providers.dart';
import 'package:tienda_al_dia/features/inventory/presentation/providers/inventory_provider.dart';
import 'package:tienda_al_dia/features/products/presentation/providers/products_provider.dart';
import 'package:tienda_al_dia/features/sales/data/datasources/sales_local_datasource.dart';
import 'package:tienda_al_dia/features/sales/data/repositories/sales_repository_impl.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/daily_sales_summary.dart';
import 'package:tienda_al_dia/features/sales/domain/repositories/sales_repository.dart';
import 'package:tienda_al_dia/features/sales/domain/services/sales_authorizer.dart';
import 'package:tienda_al_dia/features/sales/domain/usecases/get_daily_sales_summary.dart';
import 'package:tienda_al_dia/features/sales/domain/usecases/get_sale_by_id.dart';
import 'package:tienda_al_dia/features/sales/domain/usecases/get_sales_history.dart';
import 'package:tienda_al_dia/features/sales/domain/usecases/register_sale.dart';

part 'sales_providers.g.dart';

@Riverpod(keepAlive: true)
SalesRepository salesRepository(Ref ref) =>
    SalesRepositoryImpl(SalesLocalDatasource(ref.watch(appDatabaseProvider)));

@Riverpod(keepAlive: true)
SalesAuthorizer salesAuthorizer(Ref ref) => SalesAuthorizer(
  ref.watch(sessionGuardProvider),
  ref.watch(authRepositoryProvider),
);

@Riverpod(keepAlive: true)
RegisterSale registerSale(Ref ref) => RegisterSale(
  sales: ref.watch(salesRepositoryProvider),
  products: ref.watch(productsRepositoryProvider),
  authorizer: ref.watch(salesAuthorizerProvider),
  checkStock: ref.watch(checkStockAvailabilityProvider),
  applyStock: ref.watch(applyStockMovementProvider),
);

@Riverpod(keepAlive: true)
GetSaleById getSaleById(Ref ref) => GetSaleById(
  ref.watch(salesRepositoryProvider),
  ref.watch(salesAuthorizerProvider),
);

@Riverpod(keepAlive: true)
GetSalesHistory getSalesHistory(Ref ref) => GetSalesHistory(
  ref.watch(salesRepositoryProvider),
  ref.watch(salesAuthorizerProvider),
);

@Riverpod(keepAlive: true)
GetDailySalesSummary getDailySalesSummary(Ref ref) => GetDailySalesSummary(
  ref.watch(salesRepositoryProvider),
  ref.watch(salesAuthorizerProvider),
);

/// Para el Dashboard: `ref.watch(dailySalesSummaryProvider(dia))`, con la
/// fecha sin hora para no crear una consulta por cada instante.
@riverpod
Future<DailySalesSummary> dailySalesSummary(Ref ref, DateTime day) async {
  final result = await ref.watch(getDailySalesSummaryProvider)(day);
  return result.fold((failure) => throw failure, (summary) => summary);
}
