import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tienda_al_dia/features/sales/domain/services/sale_money.dart';

part 'sale_item.freezed.dart';

@freezed
abstract class SaleItem with _$SaleItem {
  const factory SaleItem({
    required String productId,
    required String productName,
    required double quantity,
    required double unitPrice,
    required double unitCost,
    required double subtotal,
  }) = _SaleItem;

  const SaleItem._();

  double get profit => SaleMoney.profit(
    subtotal: subtotal,
    unitCost: unitCost,
    quantity: quantity,
  );
}
