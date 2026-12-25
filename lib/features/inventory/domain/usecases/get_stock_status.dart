import 'package:tienda_al_dia/features/inventory/domain/entities/stock_status.dart';
import 'package:tienda_al_dia/features/inventory/domain/services/quantity_precision.dart';

class GetStockStatus {
  const GetStockStatus();

  StockStatus call({required double stock, required double minStock}) {
    final current = QuantityPrecision.normalize(stock);
    if (!stock.isFinite || current <= 0) return StockStatus.outOfStock;
    if (current <= QuantityPrecision.normalize(minStock)) {
      return StockStatus.low;
    }
    return StockStatus.optimal;
  }
}
