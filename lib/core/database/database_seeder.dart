import 'package:drift/drift.dart';
import 'package:tienda_al_dia/core/database/app_database.dart';

const _categoryOffset = 0;
const _unitOffset = 100;

const _categoryData = <(String name, String iconName)>[
  ('Bebidas', 'local_drink'),
  ('Cervezas y Tabaco', 'sports_bar'),
  ('Limpieza', 'cleaning_services'),
  ('Higiene Personal', 'soap'),
  ('Abarrotes', 'shopping_basket'),
  ('Conservas', 'inventory_2'),
  ('Snacks', 'cookie'),
  ('Lácteos', 'icecream'),
  ('Café y Bebidas Calientes', 'coffee'),
  ('Condimentos', 'restaurant'),
  ('Verduras', 'eco'),
];

const _unitData = <(String name, String abbreviation, bool allowDecimals)>[
  ('Unidad', 'und', false),
  ('Botella', 'bot', false),
  ('Lata', 'lata', false),
  ('Paquete', 'paq', false),
  ('Caja', 'caja', false),
  ('Bolsa', 'bolsa', false),
  ('Quintal', 'qq', false),
  ('Kilogramo', 'kg', true),
  ('Gramo', 'g', true),
  ('Litro', 'L', true),
  ('Libra', 'lb', true),
];

String _seedId(int offset, int index) =>
    '5eed0000-0000-4000-8000-${(offset + index).toString().padLeft(12, '0')}';

class DatabaseSeeder {
  const DatabaseSeeder(this._db);

  final AppDatabase _db;

  Future<void> seed() {
    return _db.transaction(() async {
      await _db.batch((batch) {
        batch
          ..insert(
            _db.usersTable,
            UsersTableCompanion.insert(name: 'Administrador', role: 'owner'),
          )
          ..insertAll(_db.categoriesTable, _categories())
          ..insertAll(_db.unitsTable, _units());
      });
    });
  }

  List<CategoriesTableCompanion> _categories() => [
    for (final (index, (name, iconName)) in _categoryData.indexed)
      CategoriesTableCompanion.insert(
        id: Value(_seedId(_categoryOffset, index + 1)),
        name: name,
        iconName: iconName,
      ),
  ];

  List<UnitsTableCompanion> _units() => [
    for (final (index, (name, abbreviation, allowDecimals))
        in _unitData.indexed)
      UnitsTableCompanion.insert(
        id: Value(_seedId(_unitOffset, index + 1)),
        name: name,
        abbreviation: abbreviation,
        allowDecimals: allowDecimals,
      ),
  ];
}
