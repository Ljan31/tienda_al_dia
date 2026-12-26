import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_filter.dart';
import 'package:tienda_al_dia/features/products/presentation/providers/products_provider.dart';

part 'pos_catalog_provider.g.dart';

/// Catálogo activo completo; el filtrado del POS no afecta a Productos.
@Riverpod(keepAlive: true)
Stream<List<Product>> posCatalog(Ref ref) => ref
    .watch(getProductsProvider)(const ProductFilter())
    .map((result) => result.fold((failure) => throw failure, (list) => list));

@riverpod
class PosFilterController extends _$PosFilterController {
  @override
  ProductFilter build() => const ProductFilter();

  void search(String query) => state = state.copyWith(query: query.trim());

  void selectCategory(String? categoryId) =>
      state = state.copyWith(categoryId: categoryId);
}

@riverpod
AsyncValue<List<Product>> posVisibleProducts(Ref ref) {
  final filter = ref.watch(posFilterControllerProvider);
  final query = filter.query.toLowerCase();

  return ref
      .watch(posCatalogProvider)
      .whenData(
        (products) => [
          for (final product in products)
            if ((filter.categoryId == null ||
                    product.categoryId == filter.categoryId) &&
                (query.isEmpty ||
                    product.name.toLowerCase().contains(query) ||
                    product.barcode?.toLowerCase() == query))
              product,
        ],
      );
}
