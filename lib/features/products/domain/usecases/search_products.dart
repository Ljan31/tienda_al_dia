import 'package:tienda_al_dia/features/products/domain/entities/product_filter.dart';
import 'package:tienda_al_dia/features/products/domain/validators/product_field_validators.dart';

class SearchProducts {
  const SearchProducts();

  ProductFilter call(ProductFilter current, String rawQuery) => current
      .copyWith(query: ProductFieldValidators.normalizeName(rawQuery));
}
