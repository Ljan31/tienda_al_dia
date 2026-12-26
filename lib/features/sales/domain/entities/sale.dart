import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/payment_method.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/sale_item.dart';

part 'sale.freezed.dart';

@freezed
abstract class Sale with _$Sale {
  const factory Sale({
    required String id,
    required String userId,
    required DateTime createdAt,
    required double totalAmount,
    required double totalProfit,
    required PaymentMethod paymentMethod,
    required List<SaleItem> items,
  }) = _Sale;
}
