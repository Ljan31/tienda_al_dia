import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/products/domain/either_access.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_draft.dart';
import 'package:tienda_al_dia/features/products/domain/failures/product_failure.dart';
import 'package:tienda_al_dia/features/products/domain/repositories/products_repository.dart';
import 'package:tienda_al_dia/features/products/domain/usecases/product_permissions.dart';
import 'package:tienda_al_dia/features/products/domain/validators/product_draft_validator.dart';

class UpdateProduct {
  const UpdateProduct(this._repository, this._permissions);

  final ProductsRepository _repository;
  final ProductPermissions _permissions;

  Future<Either<ProductFailure, Product>> call(
    String id,
    ProductDraft draft,
  ) async {
    final denial = await _permissions.ownerDenial();
    if (denial != null) return left(denial);

    return _repository.getProductById(id).andThen(
      (current) => _repository.getUnitById(draft.baseUnitId).andThen((unit) async {
        final unitChanged = current.baseUnitId != draft.baseUnitId;
        if (unitChanged && current.stock != 0) {
          return left(const ProductUnitChangeFailure());
        }
        return ProductDraftValidator.validate(
          draft,
          allowDecimals: unit.allowDecimals,
        ).andThenAsync((valid) => _repository.update(id, valid));
      }),
    );
  }
}
