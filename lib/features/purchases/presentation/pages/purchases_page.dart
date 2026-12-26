import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/widgets/app_primary_button.dart';
import 'package:tienda_al_dia/core/widgets/app_text_field.dart';
import 'package:tienda_al_dia/core/widgets/currency_text.dart';
import 'package:tienda_al_dia/features/products/presentation/widgets/products_message_view.dart';
import 'package:tienda_al_dia/features/purchases/presentation/providers/purchase_controllers.dart';
import 'package:tienda_al_dia/features/purchases/presentation/pages/new_purchase_page.dart';
import 'package:tienda_al_dia/features/purchases/presentation/pages/purchase_detail_page.dart';

class PurchasesPage extends ConsumerWidget {
  const PurchasesPage({super.key});

  Future<void> _pickDates(BuildContext context, WidgetRef ref) async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (range == null || !context.mounted) return;
    final end = range.end;
    ref
        .read(purchaseFilterProvider.notifier)
        .dates(range.start, DateTime(end.year, end.month, end.day + 1));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(purchaseHistoryProvider);
    final filter = ref.watch(purchaseFilterProvider);
    final filters = ref.read(purchaseFilterProvider.notifier);
    final date = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Compras'),
        actions: [
          IconButton(
            tooltip: 'Filtrar por fecha',
            icon: const Icon(Icons.date_range),
            onPressed: () => _pickDates(context, ref),
          ),
          if (filter.from != null)
            IconButton(
              tooltip: 'Quitar fechas',
              icon: const Icon(Icons.event_busy),
              onPressed: () => filters.dates(null, null),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.spaceLg),
            child: AppTextField(
              label: 'Filtrar por proveedor',
              onChanged: filters.supplier,
            ),
          ),
          Expanded(
            child: history.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const ProductsMessageView(
                icon: Icons.error_outline,
                title: 'No se pudo cargar el historial',
              ),
              data: (page) => page.items.isEmpty
                  ? const ProductsMessageView(
                      icon: Icons.local_shipping_outlined,
                      title: 'No hay compras para mostrar',
                    )
                  : ListView(
                      padding: const EdgeInsets.all(AppTheme.spaceLg),
                      children: [
                        for (final purchase in page.items)
                          Card(
                            child: ListTile(
                              title: Text(
                                purchase.supplierName ?? 'Sin proveedor',
                              ),
                              subtitle: Text(date.format(purchase.createdAt)),
                              trailing: CurrencyText(purchase.totalCost),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      PurchaseDetailPage(id: purchase.id),
                                ),
                              ),
                            ),
                          ),
                        if (page.hasMore)
                          TextButton(
                            onPressed: ref
                                .read(purchaseHistoryProvider.notifier)
                                .loadMore,
                            child: const Text('Cargar más'),
                          ),
                      ],
                    ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spaceLg),
          child: AppPrimaryButton(
            label: 'Nueva compra',
            icon: Icons.add,
            useSecondaryColor: true,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const NewPurchasePage()),
            ),
          ),
        ),
      ),
    );
  }
}
