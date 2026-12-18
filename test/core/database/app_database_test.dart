import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda_al_dia/core/database/app_database.dart';

final _uuidV4 = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.closeDatabase());

  group('seed data', () {
    test('crea las 11 categorías con UUID v4 y activas', () async {
      final categories = await db.select(db.categoriesTable).get();

      expect(categories, hasLength(11));
      expect(
        categories.map((c) => c.name),
        containsAll(<String>[
          'Bebidas',
          'Cervezas y Tabaco',
          'Limpieza',
          'Higiene Personal',
          'Abarrotes',
          'Conservas',
          'Snacks',
          'Lácteos',
          'Café y Bebidas Calientes',
          'Condimentos',
          'Verduras',
        ]),
      );
      expect(categories.every((c) => c.isActive && !c.isSynced), isTrue);
      expect(categories.every((c) => _uuidV4.hasMatch(c.id)), isTrue);
    });

    test('crea 7 unidades discretas y 4 fraccionables', () async {
      final units = await db.select(db.unitsTable).get();
      final discrete = units.where((u) => !u.allowDecimals);
      final fractional = units.where((u) => u.allowDecimals);

      expect(units, hasLength(11));
      expect(
        discrete.map((u) => u.abbreviation),
        unorderedEquals(['und', 'bot', 'lata', 'paq', 'caja', 'bolsa', 'qq']),
      );
      expect(
        fractional.map((u) => u.abbreviation),
        unorderedEquals(['kg', 'g', 'L', 'lb']),
      );
      expect(units.every((u) => _uuidV4.hasMatch(u.id)), isTrue);
    });

    test('crea el usuario Administrador sin PIN', () async {
      final users = await db.select(db.usersTable).get();

      expect(users, hasLength(1));
      expect(users.single.name, 'Administrador');
      expect(users.single.role, 'owner');
      expect(users.single.pinHash, isNull);
      expect(_uuidV4.hasMatch(users.single.id), isTrue);
    });
  });

  group('integridad', () {
    Future<void> insertProduct({String? barcode, String? categoryId}) async {
      final category = (await db.select(db.categoriesTable).get()).first;
      final unit = (await db.select(db.unitsTable).get()).first;
      await db
          .into(db.productsTable)
          .insert(
            ProductsTableCompanion.insert(
              categoryId: categoryId ?? category.id,
              baseUnitId: unit.id,
              name: 'Coca Cola 2L',
              purchasePrice: 10,
              salePrice: 12,
              barcode: Value(barcode),
            ),
          );
    }

    test('PRAGMA foreign_keys está activo', () async {
      final row = await db.customSelect('PRAGMA foreign_keys').getSingle();

      expect(row.read<int>('foreign_keys'), 1);
    });

    test('rechaza productos con categoría inexistente', () {
      expect(insertProduct(categoryId: 'no-existe'), throwsA(isA<Exception>()));
    });

    test('rechaza códigos de barras duplicados', () async {
      await insertProduct(barcode: '7771234567890');

      expect(
        insertProduct(barcode: '7771234567890'),
        throwsA(isA<Exception>()),
      );
    });

    test('permite múltiples productos sin código de barras', () async {
      await insertProduct();
      await insertProduct();

      expect(await db.select(db.productsTable).get(), hasLength(2));
    });

    test('aplica valores por defecto de stock y auditoría', () async {
      await insertProduct();
      final product = (await db.select(db.productsTable).get()).single;

      expect(product.stock, 0);
      expect(product.minStock, 5);
      expect(product.defaultConversionFactor, 1);
      expect(product.isSynced, isFalse);
      expect(_uuidV4.hasMatch(product.id), isTrue);
    });
  });
}
