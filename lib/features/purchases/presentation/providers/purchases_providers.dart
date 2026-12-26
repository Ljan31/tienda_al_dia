import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tienda_al_dia/core/database/database_provider.dart';
import 'package:tienda_al_dia/features/auth/presentation/providers/auth_providers.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/inventory_unit.dart';
import 'package:tienda_al_dia/features/inventory/presentation/providers/inventory_provider.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_filter.dart';
import 'package:tienda_al_dia/features/products/presentation/providers/products_provider.dart';
import 'package:tienda_al_dia/features/purchases/data/datasources/purchases_local_datasource.dart';
import 'package:tienda_al_dia/features/purchases/data/repositories/purchases_repository_impl.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/daily_purchases_summary.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/purchase.dart';
import 'package:tienda_al_dia/features/purchases/domain/repositories/purchases_repository.dart';
import 'package:tienda_al_dia/features/purchases/domain/services/purchases_authorizer.dart';
import 'package:tienda_al_dia/features/purchases/domain/usecases/calculate_purchase_line.dart';
import 'package:tienda_al_dia/features/purchases/domain/usecases/get_daily_purchases_summary.dart';
import 'package:tienda_al_dia/features/purchases/domain/usecases/get_purchase_by_id.dart';
import 'package:tienda_al_dia/features/purchases/domain/usecases/get_purchase_history.dart';
import 'package:tienda_al_dia/features/purchases/domain/usecases/register_purchase.dart';

part 'purchases_providers.g.dart';

@Riverpod(keepAlive: true)
PurchasesRepository purchasesRepository(Ref ref) => PurchasesRepositoryImpl(
  PurchasesLocalDatasource(ref.watch(appDatabaseProvider)),
);

@Riverpod(keepAlive: true)
PurchasesAuthorizer purchasesAuthorizer(Ref ref) => PurchasesAuthorizer(
  ref.watch(sessionGuardProvider),
  ref.watch(authRepositoryProvider),
);

@Riverpod(keepAlive: true)
CalculatePurchaseLine calculatePurchaseLine(Ref ref) =>
    CalculatePurchaseLine(ref.watch(calculatePurchaseConversionProvider));

@Riverpod(keepAlive: true)
RegisterPurchase registerPurchase(Ref ref) => RegisterPurchase(
  purchases: ref.watch(purchasesRepositoryProvider),
  products: ref.watch(productsRepositoryProvider),
  inventory: ref.watch(inventoryRepositoryProvider),
  authorizer: ref.watch(purchasesAuthorizerProvider),
  calculateLine: ref.watch(calculatePurchaseLineProvider),
  applyStock: ref.watch(applyStockMovementProvider),
);

@Riverpod(keepAlive: true)
GetPurchaseById getPurchaseById(Ref ref) => GetPurchaseById(
  ref.watch(purchasesRepositoryProvider),
  ref.watch(purchasesAuthorizerProvider),
);

@Riverpod(keepAlive: true)
GetPurchaseHistory getPurchaseHistory(Ref ref) => GetPurchaseHistory(
  ref.watch(purchasesRepositoryProvider),
  ref.watch(purchasesAuthorizerProvider),
);

@Riverpod(keepAlive: true)
GetDailyPurchasesSummary getDailyPurchasesSummary(Ref ref) =>
    GetDailyPurchasesSummary(
      ref.watch(purchasesRepositoryProvider),
      ref.watch(purchasesAuthorizerProvider),
    );

@riverpod
Stream<List<Product>> purchaseCatalog(Ref ref) => ref
    .watch(getProductsProvider)(const ProductFilter())
    .map((result) => result.fold((failure) => throw failure, (list) => list));

@riverpod
Future<List<InventoryUnit>> purchaseUnits(Ref ref) async {
  final result = await ref.watch(inventoryRepositoryProvider).getUnits();
  return result.fold((failure) => throw failure, (units) => units);
}

@riverpod
Future<Purchase> purchaseDetail(Ref ref, String id) async {
  final result = await ref.watch(getPurchaseByIdProvider)(id);
  return result.fold((failure) => throw failure, (purchase) => purchase);
}

/// Para el Dashboard; pasar la fecha sin hora.
@riverpod
Future<DailyPurchasesSummary> dailyPurchasesSummary(
  Ref ref,
  DateTime day,
) async {
  final result = await ref.watch(getDailyPurchasesSummaryProvider)(day);
  return result.fold((failure) => throw failure, (summary) => summary);
}
