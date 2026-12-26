import 'package:fpdart/fpdart.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tienda_al_dia/features/auth/presentation/controllers/session_controller.dart';
import 'package:tienda_al_dia/features/inventory/domain/failures/inventory_failure.dart';
import 'package:tienda_al_dia/features/inventory/domain/services/quantity_precision.dart';
import 'package:tienda_al_dia/features/inventory/presentation/providers/inventory_provider.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';
import 'package:tienda_al_dia/features/sales/domain/services/sale_unit.dart';
import 'package:tienda_al_dia/features/sales/presentation/models/sales_cart.dart';
import 'package:tienda_al_dia/features/sales/presentation/providers/pos_catalog_provider.dart';

part 'sales_cart_provider.g.dart';

@Riverpod(keepAlive: true)
class SalesCartController extends _$SalesCartController {
  @override
  SalesCart build() {
    // Cada sesión empieza con un carrito vacío.
    // ref.watch(sessionControllerProvider.select((user) => user?.id));
    ref.listen(sessionControllerProvider, (previous, next) {
      if (previous?.id != next?.id) {
        state = const SalesCart();
      }
    });
    ref.listen(posCatalogProvider, (_, next) {
      final products = next.value;
      if (products != null) _sync(products);
    });
    return const SalesCart();
  }

  /// Suma [quantity] a la línea del producto, o la crea.
  Either<InventoryFailure, Unit> add(Product product, [double quantity = 1]) {
    final validation = validate(product, quantity);
    if (validation.isLeft()) return validation;
    final current = state.lineFor(product.id)?.quantity ?? 0;
    return setQuantity(product, current + quantity);
  }

  Either<InventoryFailure, Unit> setQuantity(Product product, double quantity) {
    final normalized = quantity.isFinite
        ? QuantityPrecision.normalize(quantity)
        : quantity;

    return validate(product, normalized).map((_) {
      final line = CartLine(product: product, quantity: normalized);
      final exists = state.lineFor(product.id) != null;
      state = state.copyWith(
        lines: [
          for (final other in state.lines)
            other.product.id == product.id ? line : other,
          if (!exists) line,
        ],
      );
      return unit;
    });
  }

  Either<InventoryFailure, Unit> validate(Product product, double quantity) =>
      ref.read(checkStockAvailabilityProvider)(
        currentStock: product.stock,
        requestedQuantity: quantity,
        baseUnit: product.saleUnit,
      );

  void remove(String productId) => state = state.copyWith(
    lines: [
      for (final line in state.lines)
        if (line.product.id != productId) line,
    ],
  );

  void clear() => state = const SalesCart();

  void _sync(List<Product> products) {
    final byId = {for (final product in products) product.id: product};
    state = state.copyWith(
      lines: [
        for (final line in state.lines)
          line.copyWith(
            product: byId[line.product.id] ?? line.product,
            isAvailable: byId.containsKey(line.product.id),
          ),
      ],
    );
  }
}
