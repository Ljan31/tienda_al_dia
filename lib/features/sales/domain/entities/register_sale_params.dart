import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/payment_method.dart';

part 'register_sale_params.freezed.dart';

@freezed
abstract class RegisterSaleParams with _$RegisterSaleParams {
  const factory RegisterSaleParams({
    required String userId,
    required List<RegisterSaleItemParams> items,
    required PaymentMethod paymentMethod,
    double? amountReceived,
  }) = _RegisterSaleParams;
}

@freezed
abstract class RegisterSaleItemParams with _$RegisterSaleItemParams {
  /// [expectedUnitPrice] no fija el precio: solo permite rechazar la venta si
  /// cambió respecto del que vio el cajero.
  const factory RegisterSaleItemParams({
    required String productId,
    required double quantity,
    double? expectedUnitPrice,
  }) = _RegisterSaleItemParams;
}
