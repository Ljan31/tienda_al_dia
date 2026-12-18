import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_unit.dart';
import 'package:tienda_al_dia/features/products/domain/failures/product_failure.dart';
import 'package:tienda_al_dia/features/products/domain/repositories/products_repository.dart';

class GetUnits {
  const GetUnits(this._repository);

  final ProductsRepository _repository;

  Future<Either<ProductFailure, List<ProductUnit>>> call() =>
      _repository.getUnits();
}
