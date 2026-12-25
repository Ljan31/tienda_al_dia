import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/inventory_unit.dart';

part 'purchase_conversion.freezed.dart';

@freezed
abstract class PurchaseConversion with _$PurchaseConversion {
  const factory PurchaseConversion({
    required double packagesQuantity,
    required double conversionFactor,
    required double totalBaseQuantity,
    required InventoryUnit purchaseUnit,
    required InventoryUnit baseUnit,
  }) = _PurchaseConversion;
}
