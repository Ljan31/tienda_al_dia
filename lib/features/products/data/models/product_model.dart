import 'package:tienda_al_dia/core/database/app_database.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_category.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_unit.dart';

class ProductModel {
  const ProductModel({
    required this.product,
    required this.category,
    required this.unit,
  });

  final ProductRow product;
  final CategoryRow category;
  final UnitRow unit;

  Product toEntity() => Product(
    id: product.id,
    name: product.name,
    description: product.description,
    categoryId: category.id,
    categoryName: category.name,
    categoryIconName: category.iconName,
    baseUnitId: unit.id,
    baseUnitAbbreviation: unit.abbreviation,
    allowDecimals: unit.allowDecimals,
    purchasePrice: product.purchasePrice,
    salePrice: product.salePrice,
    stock: product.stock,
    minStock: product.minStock,
    barcode: product.barcode,
    imagePath: product.imagePath,
    isActive: product.isActive,
  );
}

extension CategoryRowMapper on CategoryRow {
  ProductCategory toEntity() =>
      ProductCategory(id: id, name: name, iconName: iconName);
}

extension UnitRowMapper on UnitRow {
  ProductUnit toEntity() => ProductUnit(
    id: id,
    name: name,
    abbreviation: abbreviation,
    allowDecimals: allowDecimals,
  );
}
