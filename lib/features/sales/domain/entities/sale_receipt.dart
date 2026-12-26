import 'package:freezed_annotation/freezed_annotation.dart';

part 'sale_receipt.freezed.dart';

@freezed
abstract class SaleReceipt with _$SaleReceipt {
  const factory SaleReceipt({
    required String saleId,
    required double total,
    required double profit,
    required DateTime createdAt,
    double? change,
  }) = _SaleReceipt;
}
