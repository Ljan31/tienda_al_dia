import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/products/data/datasources/products_local_datasource.dart';
import 'package:tienda_al_dia/features/products/data/models/product_model.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_category.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_draft.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_filter.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_unit.dart';
import 'package:tienda_al_dia/features/products/domain/failures/product_failure.dart';
import 'package:tienda_al_dia/features/products/domain/repositories/products_repository.dart';
import 'package:uuid/uuid.dart';

class ProductsRepositoryImpl implements ProductsRepository {
  ProductsRepositoryImpl(
    this._datasource, {
    String Function()? idGenerator,
    DateTime Function()? clock,
  }) : _newId = idGenerator ?? const Uuid().v4,
       _now = clock ?? DateTime.now;

  final ProductsLocalDatasource _datasource;
  final String Function() _newId;
  final DateTime Function() _now;

  @override
  Stream<Either<ProductFailure, List<Product>>> watchProducts(
    ProductFilter filter,
  ) => _guardStream(
    _datasource.watchProducts(filter),
    (models) => models.map((m) => m.toEntity()).toList(growable: false),
  );

  @override
  Stream<Either<ProductFailure, List<ProductCategory>>> watchCategories() =>
      _guardStream(
        _datasource.watchActiveCategories(),
        (rows) => rows.map((r) => r.toEntity()).toList(growable: false),
      );

  @override
  Future<Either<ProductFailure, List<ProductUnit>>> getUnits() =>
      _guard(() async {
        final rows = await _datasource.getUnits();
        return right(rows.map((r) => r.toEntity()).toList(growable: false));
      });

  @override
  Future<Either<ProductFailure, ProductUnit>> getUnitById(String id) =>
      _guard(() async {
        final row = await _datasource.findUnit(id);
        if (row == null) {
          return left(
            const ProductValidationFailure(
              ProductField.baseUnit,
              'La unidad seleccionada no existe.',
            ),
          );
        }
        return right(row.toEntity());
      });

  @override
  Future<Either<ProductFailure, Product>> getProductById(String id) =>
      _guard(() => _load(id));

  @override
  Future<Either<ProductFailure, Product>> create(ProductDraft draft) =>
      _guard(
        () => _datasource.transaction(() async {
          final failure = await _checkConstraints(draft);
          if (failure != null) return left(failure);

          final id = _newId();
          await _datasource.insert(id: id, draft: draft, now: _now());
          return _load(id);
        }),
      );

  @override
  Future<Either<ProductFailure, Product>> update(
    String id,
    ProductDraft draft,
  ) => _guard(
    () => _datasource.transaction(() async {
      if (await _datasource.findProduct(id) == null) {
        return left(const ProductNotFoundFailure());
      }
      final failure = await _checkConstraints(draft, excludeId: id);
      if (failure != null) return left(failure);

      await _datasource.update(id: id, draft: draft, now: _now());
      return _load(id);
    }),
  );

  @override
  Future<Either<ProductFailure, Unit>> deactivate(String id) => _guard(
    () => _datasource.transaction(() async {
      final affected = await _datasource.deactivate(id: id, now: _now());
      return affected == 0
          ? left<ProductFailure, Unit>(const ProductNotFoundFailure())
          : right<ProductFailure, Unit>(unit);
    }),
  );

  Future<Either<ProductFailure, Product>> _load(String id) async {
    final model = await _datasource.findProduct(id);
    return model == null
        ? left(const ProductNotFoundFailure())
        : right(model.toEntity());
  }

  Future<ProductFailure?> _checkConstraints(
    ProductDraft draft, {
    String? excludeId,
  }) async {
    if (!await _datasource.categoryExists(draft.categoryId)) {
      return const ProductValidationFailure(
        ProductField.category,
        'La categoría seleccionada no existe.',
      );
    }
    if (await _datasource.findUnit(draft.baseUnitId) == null) {
      return const ProductValidationFailure(
        ProductField.baseUnit,
        'La unidad seleccionada no existe.',
      );
    }
    final nameTaken = await _datasource.activeNameExists(
      name: draft.name,
      categoryId: draft.categoryId,
      excludeId: excludeId,
    );
    if (nameTaken) {
      return const ProductDuplicateFailure(
        ProductField.name,
        'Ya existe un producto con ese nombre en la categoría.',
      );
    }
    final barcode = draft.barcode;
    if (barcode != null &&
        await _datasource.barcodeExists(barcode, excludeId: excludeId)) {
      return const ProductDuplicateFailure(
        ProductField.barcode,
        'Ese código de barras ya pertenece a otro producto.',
      );
    }
    return null;
  }

  Future<Either<ProductFailure, T>> _guard<T>(
    Future<Either<ProductFailure, T>> Function() action,
  ) async {
    try {
      return await action();
    } on Exception {
      return left(const ProductStorageFailure());
    }
  }

  Stream<Either<ProductFailure, R>> _guardStream<T, R>(
    Stream<T> source,
    R Function(T value) map,
  ) async* {
    try {
      await for (final value in source) {
        yield right(map(value));
      }
    } on Exception {
      yield left(const ProductStorageFailure());
    }
  }
}
