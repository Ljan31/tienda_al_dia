import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/widgets/currency_text.dart';
import 'package:tienda_al_dia/core/widgets/stock_status_badge.dart';
import 'package:tienda_al_dia/app/home/stock_overview.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/stock_movement.dart';
import 'package:tienda_al_dia/features/inventory/domain/services/quantity_precision.dart';
import 'package:tienda_al_dia/app/home/dashboard/domain/dashboard_entities.dart';

class DashboardCard extends StatelessWidget {
  const DashboardCard({required this.title, required this.children, super.key});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppTheme.spaceSm,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          ...children,
        ],
      ),
    ),
  );
}

class AmountRow extends StatelessWidget {
  const AmountRow(this.label, this.amount, {super.key});

  final String label;
  final double amount;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppTheme.spaceSm,
    children: [
      Expanded(child: Text(label)),
      CurrencyText(amount),
    ],
  );
}

List<Widget> reportCards(BuildContext context, DashboardReport report) {
  final theme = Theme.of(context);
  final time = DateFormat('dd/MM HH:mm');
  final sales = report.sales;
  final purchases = report.purchases;

  return [
    DashboardCard(
      title: 'Ventas',
      children: [
        CurrencyText(sales.total, style: theme.textTheme.displaySmall),
        Text(sales.count == 1 ? '1 venta' : '${sales.count} ventas'),
        AmountRow('Promedio por venta', sales.average),
        AmountRow('Ganancia estimada', sales.profit),
        Text(
          'Ganancia sobre costo de compra; no descuenta gastos ni impuestos.',
          style: theme.textTheme.bodySmall,
        ),
      ],
    ),
    DashboardCard(
      title: 'Cobros por método de pago',
      children: [
        for (final MapEntry(:key, :value) in sales.byMethod.entries)
          AmountRow(key.label, value),
        const Divider(),
        AmountRow('Total registrado', sales.total),
      ],
    ),
    DashboardCard(
      title: 'Compras',
      children: [
        AmountRow(
          purchases.count == 1 ? '1 compra' : '${purchases.count} compras',
          purchases.total,
        ),
        if (purchases.bySupplier.isNotEmpty)
          Text('Por proveedor', style: theme.textTheme.titleSmall),
        for (final MapEntry(:key, :value) in purchases.bySupplier.entries)
          AmountRow(key, value),
        if (report.latestPurchases.isNotEmpty)
          Text('Últimas compras', style: theme.textTheme.titleSmall),
        for (final purchase in report.latestPurchases)
          AmountRow(
            '${time.format(purchase.createdAt)} · '
            '${purchase.items.map((i) => i.productName).join(', ')}',
            purchase.totalCost,
          ),
      ],
    ),
    DashboardCard(
      title: 'Movimientos recientes',
      children: [
        if (report.movements.isEmpty) const Text('Sin movimientos.'),
        for (final movement in report.movements)
          Row(
            spacing: AppTheme.spaceSm,
            children: [
              Icon(
                movement.type == StockMovementType.entry
                    ? Icons.south_west
                    : Icons.north_east,
                semanticLabel: movement.type == StockMovementType.entry
                    ? 'Entrada'
                    : 'Salida',
              ),
              Expanded(
                child: Text(
                  '${movement.productName}\n${time.format(movement.date)}',
                ),
              ),
              Text(
                '${movement.type == StockMovementType.entry ? '+' : '−'}'
                '${QuantityPrecision.format(movement.quantity)} '
                '${movement.unit}',
              ),
            ],
          ),
      ],
    ),
  ];
}

class InventoryAlertsCard extends StatelessWidget {
  const InventoryAlertsCard({required this.overview, super.key});

  final StockOverview overview;

  @override
  Widget build(BuildContext context) {
    final alerts = overview.needingAttention;

    return DashboardCard(
      title: 'Reposición (estado actual)',
      children: [
        Text(
          '${overview.out.length} agotados · '
          '${overview.low.length} con stock bajo',
        ),
        for (final product in alerts.take(10))
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(product.name),
              StockStatusBadge(
                stock: product.stock,
                minStock: product.minStock,
                unitAbbreviation: product.baseUnitAbbreviation,
              ),
              Text(
                'Mínimo: ${QuantityPrecision.format(product.minStock)} '
                '${product.baseUnitAbbreviation}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        if (alerts.length > 10)
          Text('Y ${alerts.length - 10} más en Inventario.'),
      ],
    );
  }
}
