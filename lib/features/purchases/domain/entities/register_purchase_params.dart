import 'package:freezed_annotation/freezed_annotation.dart';

part 'register_purchase_params.freezed.dart';

@freezed
abstract class RegisterPurchaseParams with _$RegisterPurchaseParams {
  const factory RegisterPurchaseParams({
    required String userId,
    required List<RegisterPurchaseItemParams> items,
    String? supplierName,
  }) = _RegisterPurchaseParams;
}

@freezed
abstract class RegisterPurchaseItemParams with _$RegisterPurchaseItemParams {
  const factory RegisterPurchaseItemParams({
    required String productId,
    required String purchaseUnitId,
    required String expectedBaseUnitId,
    required double packagesQuantity,
    required double conversionFactor,
    required double totalPackageCost,
  }) = _RegisterPurchaseItemParams;
}
