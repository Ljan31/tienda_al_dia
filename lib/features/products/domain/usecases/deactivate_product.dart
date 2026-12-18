import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/products/domain/failures/product_failure.dart';
import 'package:tienda_al_dia/features/products/domain/repositories/products_repository.dart';
import 'package:tienda_al_dia/features/products/domain/usecases/product_permissions.dart';

class DeactivateProduct {
  const DeactivateProduct(this._repository, this._permissions);

  final ProductsRepository _repository;
  final ProductPermissions _permissions;

  Future<Either<ProductFailure, Unit>> call(String id) async {
    final denial = await _permissions.ownerDenial();
    if (denial != null) return left(denial);
    return _repository.deactivate(id);
  }
}
