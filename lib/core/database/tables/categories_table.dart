import 'package:drift/drift.dart';
import 'package:tienda_al_dia/core/database/tables/audited_table.dart';

@DataClassName('CategoryRow')
class CategoriesTable extends Table with AuditedTable {
  @override
  String get tableName => 'categories';

  TextColumn get name => text().withLength(min: 1, max: 80)();

  TextColumn get iconName => text()();

  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}
