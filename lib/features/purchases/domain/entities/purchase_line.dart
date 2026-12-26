import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/inventory_unit.dart';

part 'purchase_line.freezed.dart';

/// Línea ya validada y calculada, todavía sin guardar.
@freezed
abstract class PurchaseLine with _$PurchaseLine {
  const factory PurchaseLine({
    required String productId,
    required String productName,
    required InventoryUnit purchaseUnit,
    required InventoryUnit baseUnit,
    required double packagesQuantity,
    required double conversionFactor,
    required double totalBaseQuantity,
    required double totalPackageCost,
    required double unitCost,
  }) = _PurchaseLine;
}
