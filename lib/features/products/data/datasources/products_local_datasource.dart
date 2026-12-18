import 'package:drift/drift.dart';
import 'package:tienda_al_dia/core/database/app_database.dart';
import 'package:tienda_al_dia/features/products/data/models/product_model.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_draft.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_filter.dart';

class ProductsLocalDatasource {
  ProductsLocalDatasource(this._db);

  final AppDatabase _db;

  Future<T> transaction<T>(Future<T> Function() action) =>
      _db.transaction(action);

  JoinedSelectStatement<HasResultSet, dynamic> _joinedSelect() {
    final p = _db.productsTable;
    final c = _db.categoriesTable;
    final u = _db.unitsTable;
    return _db.select(p).join([
      innerJoin(c, c.id.equalsExp(p.categoryId)),
      innerJoin(u, u.id.equalsExp(p.baseUnitId)),
    ]);
  }

  ProductModel _toModel(TypedResult row) => ProductModel(
    product: row.readTable(_db.productsTable),
    category: row.readTable(_db.categoriesTable),
    unit: row.readTable(_db.unitsTable),
  );

  Stream<List<ProductModel>> watchProducts(ProductFilter filter) {
    final p = _db.productsTable;
    final query = _joinedSelect()
      ..where(p.isActive.equals(true))
      ..orderBy([OrderingTerm.asc(p.name.lower())]);

    if (filter.query.isNotEmpty) {
      // query.where(p.name.contains(filter.query, caseSensitive: false));
      query.where(p.name.lower().contains(filter.query.toLowerCase()));
    }
    final categoryId = filter.categoryId;
    if (categoryId != null) {
      query.where(p.categoryId.equals(categoryId));
    }

    return query.watch().map(
      (rows) => rows.map(_toModel).toList(growable: false),
    );
  }

  Future<ProductModel?> findProduct(String id) async {
    final query = _joinedSelect()..where(_db.productsTable.id.equals(id));
    final row = await query.getSingleOrNull();
    return row == null ? null : _toModel(row);
  }

  Stream<List<CategoryRow>> watchActiveCategories() {
    final c = _db.categoriesTable;
    return (_db.select(c)
          ..where((t) => t.isActive.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch();
  }

  Future<List<UnitRow>> getUnits() {
    final u = _db.unitsTable;
    return (_db.select(u)..orderBy([(t) => OrderingTerm.asc(t.name)])).get();
  }

  Future<UnitRow?> findUnit(String id) {
    final u = _db.unitsTable;
    return (_db.select(u)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<bool> categoryExists(String id) async {
    final c = _db.categoriesTable;
    final row = await (_db.select(
      c,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row != null;
  }

  Future<bool> activeNameExists({
    required String name,
    required String categoryId,
    String? excludeId,
  }) async {
    final p = _db.productsTable;
    final query = _db.select(p)
      ..where(
        (t) =>
            t.isActive.equals(true) &
            t.categoryId.equals(categoryId) &
            t.name.lower().equals(name.toLowerCase()),
      )
      ..limit(1);
    if (excludeId != null) {
      query.where((t) => t.id.equals(excludeId).not());
    }
    return (await query.get()).isNotEmpty;
  }

  Future<bool> barcodeExists(String barcode, {String? excludeId}) async {
    final p = _db.productsTable;
    final query = _db.select(p)
      ..where((t) => t.barcode.equals(barcode))
      ..limit(1);
    if (excludeId != null) {
      query.where((t) => t.id.equals(excludeId).not());
    }
    return (await query.get()).isNotEmpty;
  }

  Future<void> insert({
    required String id,
    required ProductDraft draft,
    required DateTime now,
  }) async {
    await _db
        .into(_db.productsTable)
        .insert(
          ProductsTableCompanion.insert(
            id: Value(id),
            name: draft.name,
            categoryId: draft.categoryId,
            baseUnitId: draft.baseUnitId,
            purchasePrice: 0.0,
            salePrice: draft.salePrice,
            description: Value(draft.description),
            minStock: Value(draft.minStock),
            barcode: Value(draft.barcode),
            imagePath: Value(draft.imagePath),
            createdAt: Value(now),
            updatedAt: Value(now),
            isSynced: const Value(false),
          ),
        );
  }

  Future<int> update({
    required String id,
    required ProductDraft draft,
    required DateTime now,
  }) {
    final barcode = draft.barcode;
    final imagePath = draft.imagePath;
    return (_db.update(_db.productsTable)..where((t) => t.id.equals(id))).write(
      ProductsTableCompanion(
        name: Value(draft.name),
        description: Value(draft.description),
        categoryId: Value(draft.categoryId),
        baseUnitId: Value(draft.baseUnitId),
        salePrice: Value(draft.salePrice),
        minStock: Value(draft.minStock),
        barcode: barcode == null ? const Value.absent() : Value(barcode),
        imagePath: imagePath == null ? const Value.absent() : Value(imagePath),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }

  Future<int> deactivate({required String id, required DateTime now}) {
    return (_db.update(_db.productsTable)..where((t) => t.id.equals(id))).write(
      ProductsTableCompanion(
        isActive: const Value(false),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }
}
