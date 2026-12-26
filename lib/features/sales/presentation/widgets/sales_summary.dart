import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/widgets/app_primary_button.dart';
import 'package:tienda_al_dia/core/widgets/currency_text.dart';
import 'package:tienda_al_dia/features/sales/presentation/models/sales_cart.dart';

class SalesSummary extends StatelessWidget {
  const SalesSummary({
    required this.cart,
    required this.onOpenCart,
    required this.onCheckout,
    super.key,
  });

  final SalesCart cart;
  final VoidCallback onOpenCart;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final needsReview = !cart.isEmpty && !cart.canCheckout;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppTheme.spaceSm,
          children: [
            InkWell(
              onTap: onOpenCart,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      cart.count == 1
                          ? '1 producto en el carrito'
                          : '${cart.count} productos en el carrito',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  CurrencyText(
                    cart.total,
                    style: theme.textTheme.headlineSmall,
                  ),
                ],
              ),
            ),
            AppPrimaryButton(
              label: needsReview ? 'Revisar carrito' : 'Continuar al cobro',
              icon: Icons.point_of_sale,
              onPressed: cart.isEmpty
                  ? null
                  : needsReview
                  ? onOpenCart
                  : onCheckout,
            ),
          ],
        ),
      ),
    );
  }
}
