import 'package:drift/drift.dart';
import 'package:tienda_al_dia/core/database/tables/audited_table.dart';
import 'package:tienda_al_dia/core/database/tables/users_table.dart';

@DataClassName('SaleRow')
@TableIndex(name: 'idx_sales_created_at', columns: {#createdAt})
@TableIndex(name: 'idx_sales_user_id', columns: {#userId})
class SalesTable extends Table with AuditedTable {
  @override
  String get tableName => 'sales';

  TextColumn get userId => text().references(UsersTable, #id)();

  RealColumn get totalAmount => real()();

  RealColumn get totalProfit => real()();

  TextColumn get paymentMethod => text().withDefault(const Constant('cash'))();
}
