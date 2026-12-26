import 'package:fpdart/fpdart.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tienda_al_dia/features/auth/presentation/controllers/session_controller.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/payment_method.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/register_sale_params.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/sale_receipt.dart';
import 'package:tienda_al_dia/features/sales/domain/failures/sales_failure.dart';
import 'package:tienda_al_dia/features/sales/presentation/providers/sales_cart_provider.dart';
import 'package:tienda_al_dia/features/sales/presentation/providers/sales_providers.dart';

part 'checkout_provider.g.dart';

/// El estado indica si hay un cobro en curso.
@Riverpod(keepAlive: true)
class CheckoutController extends _$CheckoutController {
  @override
  bool build() => false;

  Future<Either<SalesFailure, SaleReceipt>> confirm(
    double amountReceived,
  ) async {
    final cart = ref.read(salesCartControllerProvider);
    final user = ref.read(sessionControllerProvider);
    if (user == null) return left(const SaleUnauthorizedFailure());
    if (state) {
      return left(const SaleQuantityFailure('El cobro ya se está procesando.'));
    }
    if (!cart.canCheckout) {
      return left(const SaleQuantityFailure('Revisa el carrito.'));
    }

    state = true;
    try {
      final result = await ref.read(registerSaleProvider)(
        RegisterSaleParams(
          userId: user.id,
          paymentMethod: PaymentMethod.cash,
          amountReceived: amountReceived,
          items: [
            for (final line in cart.lines)
              RegisterSaleItemParams(
                productId: line.product.id,
                quantity: line.quantity,
                expectedUnitPrice: line.product.salePrice,
              ),
          ],
        ),
      );
      if (result.isRight()) {
        ref.read(salesCartControllerProvider.notifier).clear();
        ref.invalidate(dailySalesSummaryProvider);
      }
      return result;
    } finally {
      state = false;
    }
  }
}
