import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';
import 'package:tienda_al_dia/features/products/domain/failures/product_failure.dart';
import 'package:tienda_al_dia/features/products/domain/repositories/products_repository.dart';

class GetProductById {
  const GetProductById(this._repository);

  final ProductsRepository _repository;

  Future<Either<ProductFailure, Product>> call(String id) =>
      _repository.getProductById(id);
}
