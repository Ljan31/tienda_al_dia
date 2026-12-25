import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/inventory_unit.dart';

part 'product_stock_info.freezed.dart';

@freezed
abstract class ProductStockInfo with _$ProductStockInfo {
  const factory ProductStockInfo({
    required String productId,
    required String productName,
    required double stock,
    required double minStock,
    required InventoryUnit baseUnit,
    required double defaultConversionFactor,
    InventoryUnit? defaultPurchaseUnit,
  }) = _ProductStockInfo;
}
