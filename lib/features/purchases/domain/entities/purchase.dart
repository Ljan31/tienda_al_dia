import 'package:freezed_annotation/freezed_annotation.dart';

part 'purchase.freezed.dart';

@freezed
abstract class Purchase with _$Purchase {
  const factory Purchase({
    required String id,
    required String userId,
    required String userName,
    required DateTime createdAt,
    required double totalCost,
    required List<PurchaseItem> items,
    String? supplierName,
  }) = _Purchase;
}

@freezed
abstract class PurchaseItem with _$PurchaseItem {
  const factory PurchaseItem({
    required String id,
    required String productId,
    required String productName,
    required String baseUnitAbbreviation,
    required String purchaseUnitName,
    required double packagesQuantity,
    required double conversionFactor,
    required double totalBaseQuantity,
    required double totalPackageCost,
    required double calculatedUnitCost,
  }) = _PurchaseItem;
}
