import 'package:fpdart/fpdart.dart' show Either, Unit;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tienda_al_dia/core/database/database_provider.dart';
import 'package:tienda_al_dia/features/products/data/datasources/products_local_datasource.dart';
import 'package:tienda_al_dia/features/products/data/repositories/products_repository_impl.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_category.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_draft.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_filter.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_unit.dart';
import 'package:tienda_al_dia/features/products/domain/entities/user_role.dart';
import 'package:tienda_al_dia/features/products/domain/failures/product_failure.dart';
import 'package:tienda_al_dia/features/products/domain/repositories/current_user_gateway.dart';
import 'package:tienda_al_dia/features/products/domain/repositories/products_repository.dart';
import 'package:tienda_al_dia/features/products/domain/usecases/create_product.dart';
import 'package:tienda_al_dia/features/products/domain/usecases/deactivate_product.dart';
import 'package:tienda_al_dia/features/products/domain/usecases/filter_products_by_category.dart';
import 'package:tienda_al_dia/features/products/domain/usecases/get_categories.dart';
import 'package:tienda_al_dia/features/products/domain/usecases/get_product_by_id.dart';
import 'package:tienda_al_dia/features/products/domain/usecases/get_products.dart';
import 'package:tienda_al_dia/features/products/domain/usecases/get_units.dart';
import 'package:tienda_al_dia/features/products/domain/usecases/product_permissions.dart';
import 'package:tienda_al_dia/features/products/domain/usecases/search_products.dart';
import 'package:tienda_al_dia/features/products/domain/usecases/update_product.dart';

part 'products_provider.g.dart';

@Riverpod(keepAlive: true)
CurrentUserGateway currentUserGateway(Ref ref) => throw UnimplementedError(
  'Sobrescribir currentUserGatewayProvider con el adaptador del módulo Auth.',
);

@Riverpod(keepAlive: true)
ProductsRepository productsRepository(Ref ref) => ProductsRepositoryImpl(
  ProductsLocalDatasource(ref.watch(appDatabaseProvider)),
);

@Riverpod(keepAlive: true)
ProductPermissions productPermissions(Ref ref) =>
    ProductPermissions(ref.watch(currentUserGatewayProvider));

@Riverpod(keepAlive: true)
GetProducts getProducts(Ref ref) =>
    GetProducts(ref.watch(productsRepositoryProvider));

@Riverpod(keepAlive: true)
GetProductById getProductById(Ref ref) =>
    GetProductById(ref.watch(productsRepositoryProvider));

@Riverpod(keepAlive: true)
GetCategories getCategories(Ref ref) =>
    GetCategories(ref.watch(productsRepositoryProvider));

@Riverpod(keepAlive: true)
GetUnits getUnits(Ref ref) => GetUnits(ref.watch(productsRepositoryProvider));

@Riverpod(keepAlive: true)
SearchProducts searchProducts(Ref ref) => const SearchProducts();

@Riverpod(keepAlive: true)
FilterProductsByCategory filterProductsByCategory(Ref ref) =>
    const FilterProductsByCategory();

@Riverpod(keepAlive: true)
CreateProduct createProduct(Ref ref) => CreateProduct(
  ref.watch(productsRepositoryProvider),
  ref.watch(productPermissionsProvider),
);

@Riverpod(keepAlive: true)
UpdateProduct updateProduct(Ref ref) => UpdateProduct(
  ref.watch(productsRepositoryProvider),
  ref.watch(productPermissionsProvider),
);

@Riverpod(keepAlive: true)
DeactivateProduct deactivateProduct(Ref ref) => DeactivateProduct(
  ref.watch(productsRepositoryProvider),
  ref.watch(productPermissionsProvider),
);

@riverpod
class ProductsFilterController extends _$ProductsFilterController {
  @override
  ProductFilter build() => const ProductFilter();

  void search(String rawQuery) =>
      state = ref.read(searchProductsProvider)(state, rawQuery);

  void selectCategory(String? categoryId) =>
      state = ref.read(filterProductsByCategoryProvider)(state, categoryId);
}

@riverpod
Stream<List<Product>> products(Ref ref) {
  final filter = ref.watch(productsFilterControllerProvider);
  return ref
      .watch(getProductsProvider)(filter)
      .map((result) => result.fold((failure) => throw failure, (list) => list));
}

@riverpod
Stream<List<ProductCategory>> productCategories(Ref ref) => ref
    .watch(getCategoriesProvider)()
    .map((result) => result.fold((failure) => throw failure, (list) => list));

@riverpod
Future<List<ProductUnit>> productUnits(Ref ref) async {
  final result = await ref.watch(getUnitsProvider)();
  return result.fold((failure) => throw failure, (list) => list);
}

@riverpod
Future<Product> productDetail(Ref ref, String id) async {
  final result = await ref.watch(getProductByIdProvider)(id);
  return result.fold((failure) => throw failure, (product) => product);
}

@riverpod
Future<UserRole> currentUserRole(Ref ref) async {
  final result = await ref.watch(currentUserGatewayProvider).currentRole();
  return result.fold((failure) => throw failure, (role) => role);
}

@riverpod
class ProductActions extends _$ProductActions {
  @override
  FutureOr<void> build() {}

  Future<Either<ProductFailure, Product>> create(ProductDraft draft) =>
      _run(() => ref.read(createProductProvider)(draft));

  Future<Either<ProductFailure, Product>> updateProduct(
    String id,
    ProductDraft draft,
  ) => _run(() async {
    final result = await ref.read(updateProductProvider)(id, draft);
    ref.invalidate(productDetailProvider(id));
    return result;
  });

  Future<Either<ProductFailure, Unit>> deactivate(String id) =>
      _run(() => ref.read(deactivateProductProvider)(id));

  Future<Either<ProductFailure, T>> _run<T>(
    Future<Either<ProductFailure, T>> Function() action,
  ) async {
    state = const AsyncLoading<void>();
    final result = await action();
    state = const AsyncData<void>(null);
    return result;
  }
}
