import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/stock_movement.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/purchase.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/payment_method.dart';
import 'package:tienda_al_dia/features/sales/domain/services/sale_money.dart';

part 'dashboard_entities.freezed.dart';

/// [from] es inclusivo y [to] exclusivo, en hora local.
typedef DateRange = ({DateTime from, DateTime to});

enum PeriodPreset {
  today('Hoy'),
  yesterday('Ayer'),
  last7('7 días'),
  last30('30 días'),
  custom('Rango');

  const PeriodPreset(this.label);

  final String label;
}

enum TopSort { amount, quantity }

/// Usa componentes de calendario, no `Duration`, para no desfasarse con
/// cambios de horario. [custom] incluye su último día.
DateRange periodRange(
  PeriodPreset preset,
  DateTime now, {
  ({DateTime first, DateTime last})? custom,
}) {
  DateTime day(DateTime base, [int offset = 0]) =>
      DateTime(base.year, base.month, base.day + offset);
  final tomorrow = day(now, 1);

  return switch (preset) {
    PeriodPreset.today => (from: day(now), to: tomorrow),
    PeriodPreset.yesterday => (from: day(now, -1), to: day(now)),
    PeriodPreset.last7 => (from: day(now, -6), to: tomorrow),
    PeriodPreset.last30 => (from: day(now, -29), to: tomorrow),
    PeriodPreset.custom =>
      custom == null
          ? (from: day(now), to: tomorrow)
          : (from: day(custom.first), to: day(custom.last, 1)),
  };
}

@freezed
abstract class SalesSummary with _$SalesSummary {
  const factory SalesSummary({
    required int count,
    required double total,
    required double profit,
    required Map<PaymentMethod, double> byMethod,
  }) = _SalesSummary;

  const SalesSummary._();

  double get average => count == 0 ? 0 : SaleMoney.round(total / count);
}

@freezed
abstract class PurchasesSummary with _$PurchasesSummary {
  const factory PurchasesSummary({
    required int count,
    required double total,
    required Map<String, double> bySupplier,
  }) = _PurchasesSummary;
}

@freezed
abstract class TopProduct with _$TopProduct {
  const factory TopProduct({
    required String productId,
    required String name,
    required String unit,
    required double quantity,
    required double amount,
    required int salesCount,
  }) = _TopProduct;
}

@freezed
abstract class MovementRecord with _$MovementRecord {
  const factory MovementRecord({
    required DateTime date,
    required String productName,
    required String unit,
    required StockMovementType type,
    required double quantity,
  }) = _MovementRecord;
}

@freezed
abstract class DashboardReport with _$DashboardReport {
  const factory DashboardReport({
    required DateRange range,
    required SalesSummary sales,
    required PurchasesSummary purchases,
    required List<TopProduct> topProducts,
    required List<MovementRecord> movements,
    @Default(<Purchase>[]) List<Purchase> latestPurchases,
  }) = _DashboardReport;
}
