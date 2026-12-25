import 'package:tienda_al_dia/core/database/app_database.dart';

/// Solo lectura sobre `products.barcode`; no escribe en la tabla.
class ProductBarcodeLookupDatasource {
  ProductBarcodeLookupDatasource(this._db);

  final AppDatabase _db;

  Future<String?> findProductId(String barcode) async {
    final products = _db.productsTable;
    final row =
        await (_db.select(products)
              ..where((t) => t.barcode.equals(barcode))
              ..limit(1))
            .getSingleOrNull();
    return row?.id;
  }
}
