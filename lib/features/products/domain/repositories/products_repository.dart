import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_category.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_draft.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_filter.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_unit.dart';
import 'package:tienda_al_dia/features/products/domain/failures/product_failure.dart';

abstract interface class ProductsRepository {
  Stream<Either<ProductFailure, List<Product>>> watchProducts(
    ProductFilter filter,
  );

  Stream<Either<ProductFailure, List<ProductCategory>>> watchCategories();

  Future<Either<ProductFailure, List<ProductUnit>>> getUnits();

  Future<Either<ProductFailure, ProductUnit>> getUnitById(String id);

  Future<Either<ProductFailure, Product>> getProductById(String id);

  /// Persiste de forma atómica; garantiza unicidad de nombre (por categoría,
  /// entre activos) y de código de barras, y deja stock y precio de compra en
  /// los valores iniciales del esquema.
  Future<Either<ProductFailure, Product>> create(ProductDraft draft);

  /// Nunca toca `purchasePrice` ni `stock`. `barcode` e `imagePath` nulos
  /// significan "sin cambios".
  Future<Either<ProductFailure, Product>> update(
    String id,
    ProductDraft draft,
  );

  Future<Either<ProductFailure, Unit>> deactivate(String id);
}
