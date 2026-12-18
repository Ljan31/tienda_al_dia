import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_category.dart';
import 'package:tienda_al_dia/features/products/domain/failures/product_failure.dart';
import 'package:tienda_al_dia/features/products/domain/repositories/products_repository.dart';

class GetCategories {
  const GetCategories(this._repository);

  final ProductsRepository _repository;

  Stream<Either<ProductFailure, List<ProductCategory>>> call() =>
      _repository.watchCategories();
}
