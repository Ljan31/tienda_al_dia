import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_draft.dart';
import 'package:tienda_al_dia/features/products/domain/failures/product_failure.dart';
import 'package:tienda_al_dia/features/products/domain/validators/product_field_validators.dart';

abstract final class ProductDraftValidator {
  static Either<ProductFailure, ProductDraft> validate(
    ProductDraft draft, {
    required bool allowDecimals,
  }) {
    final name = ProductFieldValidators.normalizeName(draft.name);
    final nameError = ProductFieldValidators.nameError(name);
    if (nameError != null) {
      return left(ProductValidationFailure(ProductField.name, nameError));
    }
    if (draft.categoryId.trim().isEmpty) {
      return left(
        const ProductValidationFailure(
          ProductField.category,
          'Selecciona una categoría.',
        ),
      );
    }
    if (draft.baseUnitId.trim().isEmpty) {
      return left(
        const ProductValidationFailure(
          ProductField.baseUnit,
          'Selecciona la unidad base de venta.',
        ),
      );
    }
    final priceError = ProductFieldValidators.salePriceError(draft.salePrice);
    if (priceError != null) {
      return left(ProductValidationFailure(ProductField.salePrice, priceError));
    }
    final minStockError = ProductFieldValidators.minStockError(
      draft.minStock,
      allowDecimals: allowDecimals,
    );
    if (minStockError != null) {
      return left(
        ProductValidationFailure(ProductField.minStock, minStockError),
      );
    }

    return right(
      draft.copyWith(
        name: name,
        description: _blankToNull(draft.description),
        barcode: _blankToNull(draft.barcode),
        imagePath: _blankToNull(draft.imagePath),
        salePrice: ProductFieldValidators.roundMoney(draft.salePrice),
      ),
    );
  }

  static String? _blankToNull(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
