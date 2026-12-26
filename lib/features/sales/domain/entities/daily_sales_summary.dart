import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/payment_method.dart';

part 'daily_sales_summary.freezed.dart';

@freezed
abstract class DailySalesSummary with _$DailySalesSummary {
  const factory DailySalesSummary({
    required DateTime day,
    required int salesCount,
    required double totalAmount,
    required double totalProfit,
    required Map<PaymentMethod, double> totalsByMethod,
  }) = _DailySalesSummary;
}
