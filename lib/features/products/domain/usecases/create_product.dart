import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/products/domain/either_access.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_draft.dart';
import 'package:tienda_al_dia/features/products/domain/failures/product_failure.dart';
import 'package:tienda_al_dia/features/products/domain/repositories/products_repository.dart';
import 'package:tienda_al_dia/features/products/domain/usecases/product_permissions.dart';
import 'package:tienda_al_dia/features/products/domain/validators/product_draft_validator.dart';

class CreateProduct {
  const CreateProduct(this._repository, this._permissions);

  final ProductsRepository _repository;
  final ProductPermissions _permissions;

  Future<Either<ProductFailure, Product>> call(ProductDraft draft) async {
    final denial = await _permissions.ownerDenial();
    if (denial != null) return left(denial);

    return _repository
        .getUnitById(draft.baseUnitId)
        .andThen(
          (unit) => ProductDraftValidator.validate(
            draft,
            allowDecimals: unit.allowDecimals,
          ).andThenAsync(_repository.create),
        );
  }
}
