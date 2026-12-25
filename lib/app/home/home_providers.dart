import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tienda_al_dia/app/home/stock_overview.dart';
import 'package:tienda_al_dia/features/inventory/presentation/providers/inventory_provider.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_filter.dart';
import 'package:tienda_al_dia/features/products/presentation/providers/products_provider.dart';

part 'home_providers.g.dart';

/// Catálogo activo completo, sin la búsqueda ni la categoría de la pantalla
/// Productos. Reutiliza el caso de uso y el repositorio de Products.
@riverpod
Stream<List<Product>> allActiveProducts(Ref ref) => ref
    .watch(getProductsProvider)(const ProductFilter())
    .map((result) => result.fold((failure) => throw failure, (list) => list));

@riverpod
AsyncValue<StockOverview> stockOverview(Ref ref) {
  final classify = ref.watch(getStockStatusProvider);
  return ref
      .watch(allActiveProductsProvider)
      .whenData((products) => StockOverview.classify(products, classify));
}
