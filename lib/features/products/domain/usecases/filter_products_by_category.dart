import 'package:tienda_al_dia/features/products/domain/entities/product_filter.dart';

class FilterProductsByCategory {
  const FilterProductsByCategory();

  ProductFilter call(ProductFilter current, String? categoryId) =>
      current.copyWith(categoryId: categoryId);
}
