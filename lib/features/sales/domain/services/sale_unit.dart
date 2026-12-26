import 'package:tienda_al_dia/features/inventory/domain/entities/inventory_unit.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';

extension ProductSaleUnit on Product {
  InventoryUnit get saleUnit => InventoryUnit(
    id: baseUnitId,
    name: baseUnitAbbreviation,
    abbreviation: baseUnitAbbreviation,
    allowDecimals: allowDecimals,
  );
}
