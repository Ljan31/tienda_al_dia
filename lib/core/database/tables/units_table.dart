import 'package:drift/drift.dart';
import 'package:tienda_al_dia/core/database/tables/audited_table.dart';

@DataClassName('UnitRow')
class UnitsTable extends Table with AuditedTable {
  @override
  String get tableName => 'units';

  TextColumn get name => text().withLength(min: 1, max: 40)();

  TextColumn get abbreviation => text().withLength(min: 1, max: 10)();

  BoolColumn get allowDecimals => boolean()();
}
