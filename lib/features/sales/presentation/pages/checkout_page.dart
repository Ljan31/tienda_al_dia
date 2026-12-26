import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/widgets/app_primary_button.dart';
import 'package:tienda_al_dia/core/widgets/app_text_field.dart';
import 'package:tienda_al_dia/core/widgets/currency_text.dart';
import 'package:tienda_al_dia/features/inventory/domain/services/quantity_precision.dart';
import 'package:tienda_al_dia/features/products/presentation/widgets/products_message_view.dart';
import 'package:tienda_al_dia/features/sales/presentation/models/money.dart';
import 'package:tienda_al_dia/features/sales/presentation/models/sales_cart.dart';
import 'package:tienda_al_dia/features/sales/presentation/providers/checkout_provider.dart';
import 'package:tienda_al_dia/features/sales/presentation/providers/sales_cart_provider.dart';
import 'package:tienda_al_dia/features/sales/presentation/widgets/payment_summary.dart';

class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({super.key});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  final _controller = TextEditingController();

  double? get _received => double.tryParse(_controller.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _confirm(SalesCart cart, double received) async {
    FocusScope.of(context).unfocus();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Confirmar venta'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppTheme.spaceSm,
          children: [
            for (final line in cart.lines)
              Row(
                spacing: AppTheme.spaceSm,
                children: [
                  Expanded(
                    child: Text(
                      '${QuantityPrecision.format(line.quantity)} '
                      '${line.product.baseUnitAbbreviation} · '
                      '${line.product.name}',
                    ),
                  ),
                  CurrencyText(
                    line.subtotal,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            PaymentSummary(total: cart.total, received: received),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Volver'),
          ),
          AppPrimaryButton(
            label: 'Confirmar cobro',
            expand: false,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (accepted != true || !mounted) return;
    // El stock o los precios pudieron cambiar mientras el diálogo estaba abierto.
    if (ref.read(salesCartControllerProvider) != cart) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El carrito cambió. Revísalo de nuevo.')),
      );
      return;
    }

    final result = await ref
        .read(checkoutControllerProvider.notifier)
        .confirm(received);
    if (!mounted) return;

    await result.fold(
      (failure) async =>
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(failure.message))),
      (receipt) async {
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text('Venta registrada'),
            content: PaymentSummary(total: receipt.total, received: received),
            actions: [
              AppPrimaryButton(
                label: 'Nueva venta',
                expand: false,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        );
        if (mounted) Navigator.of(context).pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(salesCartControllerProvider);
    final isSubmitting = ref.watch(checkoutControllerProvider);
    final received = _received;
    final isEnough =
        received != null &&
        Money.change(total: cart.total, received: received) >= 0;

    return PopScope(
      canPop: !isSubmitting,
      child: Scaffold(
        appBar: AppBar(title: const Text('Cobro')),
        body: cart.isEmpty
            ? const ProductsMessageView(
                icon: Icons.shopping_cart_outlined,
                title: 'No hay productos por cobrar',
              )
            : ListView(
                padding: const EdgeInsets.all(AppTheme.spaceLg),
                children: [
                  PaymentSummary(total: cart.total, received: received),
                  const SizedBox(height: AppTheme.spaceLg),
                  AppTextField.numeric(
                    label: 'Monto recibido',
                    prefixText: 'Bs. ',
                    allowDecimals: true,
                    controller: _controller,
                    enabled: !isSubmitting,
                    onChanged: (_) => setState(() {}),
                  ),
                  TextButton(
                    onPressed: isSubmitting
                        ? null
                        : () => setState(
                            () => _controller.text = cart.total.toStringAsFixed(
                              2,
                            ),
                          ),
                    child: const Text('Monto exacto'),
                  ),
                  if (!cart.canCheckout)
                    const Text('El carrito cambió. Vuelve atrás y revísalo.'),
                ],
              ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppTheme.spaceLg,
              AppTheme.spaceSm,
              AppTheme.spaceLg,
              AppTheme.spaceLg + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: AppPrimaryButton(
              label: 'Cobrar',
              icon: Icons.check,
              isLoading: isSubmitting,
              onPressed: cart.canCheckout && isEnough
                  ? () => _confirm(cart, received)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
