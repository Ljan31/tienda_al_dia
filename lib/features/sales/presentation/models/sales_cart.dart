import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tienda_al_dia/features/inventory/domain/services/quantity_precision.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';
import 'package:tienda_al_dia/features/sales/presentation/models/money.dart';

part 'sales_cart.freezed.dart';

@freezed
abstract class CartLine with _$CartLine {
  const factory CartLine({
    required Product product,
    required double quantity,
    @Default(true) bool isAvailable,
  }) = _CartLine;

  const CartLine._();

  double get subtotal => Money.subtotal(product.salePrice, quantity);

  bool get exceedsStock =>
      QuantityPrecision.normalize(quantity) >
      QuantityPrecision.normalize(product.stock);

  bool get isValid =>
      isAvailable &&
      !exceedsStock &&
      (product.allowDecimals || quantity == quantity.truncateToDouble());
}

@freezed
abstract class SalesCart with _$SalesCart {
  const factory SalesCart({@Default(<CartLine>[]) List<CartLine> lines}) =
      _SalesCart;

  const SalesCart._();

  bool get isEmpty => lines.isEmpty;

  int get count => lines.length;

  double get total => Money.sum(lines.map((line) => line.subtotal));

  bool get canCheckout => !isEmpty && lines.every((line) => line.isValid);

  CartLine? lineFor(String productId) {
    for (final line in lines) {
      if (line.product.id == productId) return line;
    }
    return null;
  }
}
