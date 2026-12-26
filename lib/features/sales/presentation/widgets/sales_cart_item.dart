import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/widgets/currency_text.dart';
import 'package:tienda_al_dia/features/inventory/domain/services/quantity_precision.dart';
import 'package:tienda_al_dia/features/sales/presentation/models/sales_cart.dart';
import 'package:tienda_al_dia/features/sales/presentation/providers/sales_cart_provider.dart';
import 'package:tienda_al_dia/features/sales/presentation/widgets/quantity_dialog.dart';

class SalesCartItem extends ConsumerWidget {
  const SalesCartItem({required this.line, super.key});

  final CartLine line;

  String? get _issue {
    if (!line.isAvailable) return 'Ya no está disponible. Quítalo.';
    if (line.exceedsStock) {
      return 'Solo quedan ${QuantityPrecision.format(line.product.stock)} '
          '${line.product.baseUnitAbbreviation}.';
    }
    return line.isValid ? null : 'Corrige la cantidad.';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final controller = ref.read(salesCartControllerProvider.notifier);
    final product = line.product;
    final quantity = QuantityPrecision.format(line.quantity);
    final canIncrease = controller
        .validate(product, QuantityPrecision.normalize(line.quantity + 1))
        .isRight();
    final issue = _issue;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppTheme.spaceXs,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(product.name, style: theme.textTheme.titleSmall),
                ),
                IconButton(
                  tooltip: 'Eliminar',
                  icon: const Icon(Icons.delete_outline),
                  color: theme.colorScheme.error,
                  onPressed: () => controller.remove(product.id),
                ),
              ],
            ),
            Wrap(
              spacing: AppTheme.spaceXs,
              children: [
                CurrencyText(
                  product.salePrice,
                  style: theme.textTheme.bodyMedium,
                ),
                Text('por ${product.baseUnitAbbreviation}'),
              ],
            ),
            Row(
              children: [
                IconButton.outlined(
                  tooltip: 'Disminuir',
                  icon: const Icon(Icons.remove),
                  onPressed: line.quantity > 1
                      ? () => controller.setQuantity(product, line.quantity - 1)
                      : null,
                ),
                TextButton(
                  onPressed: () => showQuantityDialog(
                    context,
                    product: product,
                    initialValue: quantity,
                    submit: (value) => controller
                        .setQuantity(product, value)
                        .fold((failure) => failure.message, (_) => null),
                  ),
                  child: Text('$quantity ${product.baseUnitAbbreviation}'),
                ),
                IconButton.outlined(
                  tooltip: 'Aumentar',
                  icon: const Icon(Icons.add),
                  onPressed: canIncrease ? () => controller.add(product) : null,
                ),
                const Spacer(),
                CurrencyText(line.subtotal),
              ],
            ),
            if (issue != null)
              Text(
                issue,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
