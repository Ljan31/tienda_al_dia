import 'package:drift/drift.dart';
import 'package:tienda_al_dia/core/database/tables/audited_table.dart';
import 'package:tienda_al_dia/core/database/tables/users_table.dart';

@DataClassName('PurchaseRow')
@TableIndex(name: 'idx_purchases_created_at', columns: {#createdAt})
@TableIndex(name: 'idx_purchases_user_id', columns: {#userId})
class PurchasesTable extends Table with AuditedTable {
  @override
  String get tableName => 'purchases';

  TextColumn get userId => text().references(UsersTable, #id)();

  TextColumn get supplierName => text().nullable()();

  RealColumn get totalCost => real()();
}
