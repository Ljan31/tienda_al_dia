import 'package:freezed_annotation/freezed_annotation.dart';

part 'sale_request.freezed.dart';

@freezed
abstract class SaleRequest with _$SaleRequest {
  const factory SaleRequest({
    required List<SaleRequestItem> items,
    required double amountReceived,
    @Default('cash') String paymentMethod,
  }) = _SaleRequest;
}

@freezed
abstract class SaleRequestItem with _$SaleRequestItem {
  /// [quantity] está expresada en la unidad base [baseUnitId].
  /// [unitPrice] es el precio que vio el cajero al confirmar.
  const factory SaleRequestItem({
    required String productId,
    required String baseUnitId,
    required double quantity,
    required double unitPrice,
  }) = _SaleRequestItem;
}
