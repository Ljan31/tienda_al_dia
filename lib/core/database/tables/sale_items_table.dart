import 'package:drift/drift.dart';
import 'package:tienda_al_dia/core/database/tables/audited_table.dart';
import 'package:tienda_al_dia/core/database/tables/products_table.dart';
import 'package:tienda_al_dia/core/database/tables/sales_table.dart';

@DataClassName('SaleItemRow')
@TableIndex(name: 'idx_sale_items_sale_id', columns: {#saleId})
@TableIndex(name: 'idx_sale_items_product_id', columns: {#productId})
class SaleItemsTable extends Table with AuditedTable {
  @override
  String get tableName => 'sale_items';

  TextColumn get saleId => text().references(SalesTable, #id)();

  TextColumn get productId => text().references(ProductsTable, #id)();

  RealColumn get quantity => real()();

  RealColumn get unitPrice => real()();

  RealColumn get unitCost => real()();

  RealColumn get subtotal => real()();
}
