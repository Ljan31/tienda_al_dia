import 'package:tienda_al_dia/core/database/app_database.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/inventory_unit.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/product_stock_info.dart';

extension InventoryUnitRowMapper on UnitRow {
  InventoryUnit toInventoryUnit() => InventoryUnit(
    id: id,
    name: name,
    abbreviation: abbreviation,
    allowDecimals: allowDecimals,
  );
}

class StockMovementModel {
  const StockMovementModel({
    required this.product,
    required this.baseUnit,
    this.purchaseUnit,
  });

  final ProductRow product;
  final UnitRow baseUnit;
  final UnitRow? purchaseUnit;

  ProductStockInfo toEntity() => ProductStockInfo(
    productId: product.id,
    productName: product.name,
    stock: product.stock,
    minStock: product.minStock,
    baseUnit: baseUnit.toInventoryUnit(),
    defaultPurchaseUnit: purchaseUnit?.toInventoryUnit(),
    defaultConversionFactor: product.defaultConversionFactor,
  );
}
