import 'package:drift/drift.dart';
import 'package:tienda_al_dia/core/database/tables/audited_table.dart';
import 'package:tienda_al_dia/core/database/tables/categories_table.dart';
import 'package:tienda_al_dia/core/database/tables/units_table.dart';

@DataClassName('ProductRow')
@TableIndex(name: 'idx_products_name', columns: {#name})
@TableIndex(name: 'idx_products_barcode', columns: {#barcode}, unique: true)
@TableIndex(name: 'idx_products_category_id', columns: {#categoryId})
class ProductsTable extends Table with AuditedTable {
  @override
  String get tableName => 'products';

  TextColumn get categoryId => text().references(CategoriesTable, #id)();

  TextColumn get baseUnitId => text().references(UnitsTable, #id)();

  TextColumn get defaultPurchaseUnitId =>
      text().nullable().references(UnitsTable, #id)();

  RealColumn get defaultConversionFactor =>
      real().withDefault(const Constant(1))();

  TextColumn get barcode => text().nullable()();

  TextColumn get name => text().withLength(min: 1, max: 120)();

  TextColumn get description => text().nullable()();

  RealColumn get purchasePrice => real()();

  RealColumn get salePrice => real()();

  RealColumn get stock => real().withDefault(const Constant(0))();

  RealColumn get minStock => real().withDefault(const Constant(5))();

  TextColumn get imagePath => text().nullable()();

  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}
