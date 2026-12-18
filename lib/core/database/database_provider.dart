import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tienda_al_dia/core/database/app_database.dart';

part 'database_provider.g.dart';

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final database = AppDatabase();
  ref.onDispose(database.closeDatabase);
  return database;
}
