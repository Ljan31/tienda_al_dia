enum ProductField { name, category, baseUnit, salePrice, minStock, barcode }

sealed class ProductFailure implements Exception {
  const ProductFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

final class ProductPermissionFailure extends ProductFailure {
  const ProductPermissionFailure()
    : super('Solo el propietario puede modificar el catálogo.');
}

final class ProductValidationFailure extends ProductFailure {
  const ProductValidationFailure(this.field, super.message);

  final ProductField field;
}

final class ProductDuplicateFailure extends ProductFailure {
  const ProductDuplicateFailure(this.field, super.message);

  final ProductField field;
}

final class ProductNotFoundFailure extends ProductFailure {
  const ProductNotFoundFailure() : super('El producto no existe.');
}

final class ProductUnitChangeFailure extends ProductFailure {
  const ProductUnitChangeFailure()
    : super(
        'No se puede cambiar la unidad base de un producto con stock. '
        'El stock se guarda en la unidad base.',
      );
}

final class ProductStorageFailure extends ProductFailure {
  const ProductStorageFailure()
    : super('No se pudo acceder a los datos locales. Intenta de nuevo.');
}
