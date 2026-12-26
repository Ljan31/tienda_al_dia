import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/widgets/app_primary_button.dart';
import 'package:tienda_al_dia/core/widgets/currency_text.dart';
import 'package:tienda_al_dia/app/home/home_providers.dart';
import 'package:tienda_al_dia/app/session/owner_only.dart';
import 'package:tienda_al_dia/app/home/dashboard/domain/dashboard_entities.dart';
import 'package:tienda_al_dia/app/home/dashboard/presentation/dashboard_providers.dart';
import 'package:tienda_al_dia/app/home/dashboard/presentation/dashboard_sections.dart';
import 'package:tienda_al_dia/features/inventory/domain/services/quantity_precision.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) => const OwnerOnly(child: _Dashboard());
}

class _Dashboard extends ConsumerWidget {
  const _Dashboard();

  Future<void> _select(
    BuildContext context,
    WidgetRef ref,
    PeriodPreset preset,
  ) async {
    final filter = ref.read(dashboardFilterProvider.notifier);
    if (preset != PeriodPreset.custom) return filter.preset(preset);

    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (range != null && context.mounted) {
      filter.custom(range.start, range.end);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final filter = ref.watch(dashboardFilterProvider);
    final report = ref.watch(dashboardReportProvider);
    final overview = ref.watch(stockOverviewProvider);
    final date = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(title: const Text('TiendaAlDía · Resumen')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(dashboardReportProvider.future),
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.spaceLg),
          children: [
            Wrap(
              spacing: AppTheme.spaceSm,
              children: [
                for (final preset in PeriodPreset.values)
                  ChoiceChip(
                    label: Text(preset.label),
                    selected: filter.preset == preset,
                    onSelected: (_) => _select(context, ref, preset),
                  ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceMd),
            ...report.when(
              skipLoadingOnReload: false,
              skipLoadingOnRefresh: true,
              loading: () => const [Center(child: CircularProgressIndicator())],
              error: (_, _) => [
                const Text('No se pudo cargar el resumen.'),
                AppPrimaryButton(
                  label: 'Reintentar',
                  onPressed: () => ref.invalidate(dashboardReportProvider),
                ),
              ],
              data: (data) => [
                Text(
                  '${date.format(data.range.from)} al '
                  '${date.format(DateTime(data.range.to.year, data.range.to.month, data.range.to.day - 1))}',
                  style: theme.textTheme.bodySmall,
                ),
                ...reportCards(context, data),
                DashboardCard(
                  title: 'Productos más vendidos',
                  children: [
                    SegmentedButton<TopSort>(
                      segments: const [
                        ButtonSegment(
                          value: TopSort.amount,
                          label: Text('Por importe'),
                        ),
                        ButtonSegment(
                          value: TopSort.quantity,
                          label: Text('Por cantidad'),
                        ),
                      ],
                      selected: {filter.sort},
                      onSelectionChanged: (value) => ref
                          .read(dashboardFilterProvider.notifier)
                          .sort(value.single),
                    ),
                    if (data.topProducts.isEmpty)
                      const Text('Sin ventas en este período.'),
                    for (final (index, item) in data.topProducts.indexed)
                      Row(
                        spacing: AppTheme.spaceSm,
                        children: [
                          Text('${index + 1}.'),
                          Expanded(
                            child: Text(
                              '${item.name}\n'
                              '${QuantityPrecision.format(item.quantity)} '
                              '${item.unit} en ${item.salesCount} ventas',
                            ),
                          ),
                          CurrencyText(item.amount),
                        ],
                      ),
                  ],
                ),
              ],
            ),
            overview.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const Text('No se pudo cargar el inventario.'),
              data: (data) => InventoryAlertsCard(overview: data),
            ),
          ],
        ),
      ),
    );
  }
}
