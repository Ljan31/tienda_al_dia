import 'package:tienda_al_dia/features/inventory/domain/entities/stock_status.dart';
import 'package:tienda_al_dia/features/inventory/domain/usecases/get_stock_status.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';

/// Agrupa productos según `GetStockStatus` (Equipo 3); no define reglas propias.
class StockOverview {
  const StockOverview({
    required this.optimal,
    required this.low,
    required this.out,
  });

  factory StockOverview.classify(List<Product> products, GetStockStatus status) {
    final optimal = <Product>[];
    final low = <Product>[];
    final out = <Product>[];

    for (final product in products) {
      final bucket = switch (status(
        stock: product.stock,
        minStock: product.minStock,
      )) {
        StockStatus.optimal => optimal,
        StockStatus.low => low,
        StockStatus.outOfStock => out,
      };
      bucket.add(product);
    }
    return StockOverview(optimal: optimal, low: low, out: out);
  }

  final List<Product> optimal;
  final List<Product> low;
  final List<Product> out;

  int get total => optimal.length + low.length + out.length;

  /// Agotados primero, luego stock bajo; cada grupo conserva el orden recibido.
  List<Product> get needingAttention => [...out, ...low];

  List<Product> get all => [...optimal, ...low, ...out];
}
