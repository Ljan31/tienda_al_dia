import 'package:drift/drift.dart';
import 'package:tienda_al_dia/core/database/tables/audited_table.dart';
import 'package:tienda_al_dia/core/database/tables/products_table.dart';
import 'package:tienda_al_dia/core/database/tables/purchases_table.dart';

@DataClassName('PurchaseItemRow')
@TableIndex(name: 'idx_purchase_items_purchase_id', columns: {#purchaseId})
@TableIndex(name: 'idx_purchase_items_product_id', columns: {#productId})
class PurchaseItemsTable extends Table with AuditedTable {
  @override
  String get tableName => 'purchase_items';

  TextColumn get purchaseId => text().references(PurchasesTable, #id)();

  TextColumn get productId => text().references(ProductsTable, #id)();

  TextColumn get purchaseUnitName => text()();

  RealColumn get packagesQuantity => real()();

  RealColumn get conversionFactor => real()();

  RealColumn get totalBaseQuantity => real()();

  RealColumn get totalPackageCost => real()();

  RealColumn get calculatedUnitCost => real()();
}
