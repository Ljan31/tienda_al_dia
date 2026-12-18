import 'package:drift/drift.dart';
import 'package:tienda_al_dia/core/database/tables/audited_table.dart';

@DataClassName('UserRow')
class UsersTable extends Table with AuditedTable {
  @override
  String get tableName => 'users';

  TextColumn get name => text().withLength(min: 1, max: 80)();

  TextColumn get role => text().check(role.isIn(const ['owner', 'cashier']))();

  TextColumn get pinHash => text().nullable()();

  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}
