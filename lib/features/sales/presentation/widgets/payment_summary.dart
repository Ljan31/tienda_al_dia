import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/widgets/currency_text.dart';
import 'package:tienda_al_dia/features/sales/presentation/models/money.dart';

class PaymentSummary extends StatelessWidget {
  const PaymentSummary({required this.total, this.received, super.key});

  final double total;
  final double? received;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amount = received;
    final change = amount == null
        ? null
        : Money.change(total: total, received: amount);

    Widget row(String label, double value) => Row(
      children: [
        Expanded(child: Text(label, style: theme.textTheme.titleMedium)),
        CurrencyText(value, style: theme.textTheme.headlineSmall),
      ],
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppTheme.spaceSm,
          children: [
            row('Total', total),
            if (amount != null) row('Recibido', amount),
            if (change != null && change >= 0) row('Vuelto', change),
            if (change != null && change < 0)
              Text(
                'Dinero insuficiente. Faltan ${CurrencyText.format(-change)}.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
