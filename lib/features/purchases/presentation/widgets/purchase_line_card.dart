import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/widgets/currency_text.dart';
import 'package:tienda_al_dia/features/inventory/domain/services/quantity_precision.dart';

class PurchaseLineCard extends StatelessWidget {
  const PurchaseLineCard({
    required this.productName,
    required this.packages,
    required this.purchaseUnit,
    required this.factor,
    required this.total,
    required this.baseUnit,
    required this.cost,
    required this.unitCost,
    this.onRemove,
    super.key,
  });

  final String productName;
  final double packages;
  final String purchaseUnit;
  final double factor;
  final double total;
  final String baseUnit;
  final double cost;
  final double unitCost;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget amount(String label, double value) => Row(
      children: [
        Expanded(child: Text(label)),
        CurrencyText(value, style: theme.textTheme.titleSmall),
      ],
    );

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
                  child: Text(productName, style: theme.textTheme.titleMedium),
                ),
                if (onRemove != null)
                  IconButton(
                    tooltip: 'Eliminar',
                    icon: const Icon(Icons.delete_outline),
                    color: theme.colorScheme.error,
                    onPressed: onRemove,
                  ),
              ],
            ),
            Text(
              '${QuantityPrecision.format(packages)} × $purchaseUnit '
              '(${QuantityPrecision.format(factor)} $baseUnit c/u) = '
              '${QuantityPrecision.format(total)} $baseUnit',
            ),
            amount('Costo del lote', cost),
            amount('Costo por $baseUnit', unitCost),
          ],
        ),
      ),
    );
  }
}
