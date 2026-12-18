import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_filter.dart';
import 'package:tienda_al_dia/features/products/domain/failures/product_failure.dart';
import 'package:tienda_al_dia/features/products/domain/repositories/products_repository.dart';

class GetProducts {
  const GetProducts(this._repository);

  final ProductsRepository _repository;

  Stream<Either<ProductFailure, List<Product>>> call(ProductFilter filter) =>
      _repository.watchProducts(filter);
}
