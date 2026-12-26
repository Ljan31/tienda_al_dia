import 'package:freezed_annotation/freezed_annotation.dart';

part 'daily_purchases_summary.freezed.dart';

@freezed
abstract class DailyPurchasesSummary with _$DailyPurchasesSummary {
  /// En [totalsBySupplier] la clave vacía agrupa las compras sin proveedor.
  const factory DailyPurchasesSummary({
    required DateTime day,
    required int purchasesCount,
    required double totalCost,
    required Map<String, double> totalsBySupplier,
  }) = _DailyPurchasesSummary;
}
