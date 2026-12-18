import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

const uuid = Uuid();

mixin AuditedTable on Table {
  TextColumn get id => text().clientDefault(uuid.v4)();

  DateTimeColumn get createdAt => dateTime().clientDefault(DateTime.now)();

  DateTimeColumn get updatedAt => dateTime().clientDefault(DateTime.now)();

  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
