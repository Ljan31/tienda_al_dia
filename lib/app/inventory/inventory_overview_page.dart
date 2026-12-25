import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/app/home/home_providers.dart';
import 'package:tienda_al_dia/app/home/stock_overview.dart';
import 'package:tienda_al_dia/app/shell/shell_providers.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';
import 'package:tienda_al_dia/features/products/domain/failures/product_failure.dart';
import 'package:tienda_al_dia/features/products/presentation/pages/product_detail_page.dart';
import 'package:tienda_al_dia/features/products/presentation/widgets/product_card.dart';
import 'package:tienda_al_dia/features/products/presentation/widgets/products_message_view.dart';

/// Vista de solo lectura de existencias. El stock cambia únicamente con las
/// operaciones de Inventario, Compras y Ventas.
class InventoryOverviewPage extends ConsumerWidget {
  const InventoryOverviewPage({super.key});

  static List<Product> _visible(StockOverview data, InventoryFilter filter) =>
      switch (filter) {
        InventoryFilter.all => data.all,
        InventoryFilter.low => data.low,
        InventoryFilter.out => data.out,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(stockOverviewProvider);
    final filter = ref.watch(inventoryFilterControllerProvider);
    final controller = ref.read(inventoryFilterControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Inventario')),
      body: overview.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ProductsMessageView(
          icon: Icons.error_outline,
          title: 'No se pudo cargar el inventario',
          message: error is ProductFailure ? error.message : null,
        ),
        data: (data) {
          final items = [..._visible(data, filter)]
            ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

          return Column(
            children: [
              SizedBox(
                height: 56,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.all(AppTheme.spaceLg),
                  children: [
                    for (final (value, label, count) in [
                      (InventoryFilter.all, 'Todos', data.total),
                      (InventoryFilter.low, 'Stock bajo', data.low.length),
                      (InventoryFilter.out, 'Agotados', data.out.length),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: AppTheme.spaceSm),
                        child: ChoiceChip(
                          label: Text('$label ($count)'),
                          selected: filter == value,
                          onSelected: (_) => controller.select(value),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? _EmptyState(filter: filter, hasProducts: data.total > 0)
                    : ListView.separated(
                        padding: const EdgeInsets.all(AppTheme.spaceLg),
                        itemCount: items.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppTheme.spaceSm),
                        itemBuilder: (context, index) {
                          final product = items[index];
                          return ProductCard(
                            product: product,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    ProductDetailPage(productId: product.id),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.filter, required this.hasProducts});

  final InventoryFilter filter;
  final bool hasProducts;

  @override
  Widget build(BuildContext context) {
    if (!hasProducts) {
      return const ProductsMessageView(
        icon: Icons.inventory_2_outlined,
        title: 'Aún no hay productos',
        message: 'Registra productos en el catálogo para ver su stock.',
      );
    }
    return switch (filter) {
      InventoryFilter.low => const ProductsMessageView(
        icon: Icons.check_circle_outline,
        title: 'Sin productos con stock bajo',
      ),
      InventoryFilter.out => const ProductsMessageView(
        icon: Icons.check_circle_outline,
        title: 'Sin productos agotados',
      ),
      InventoryFilter.all => const ProductsMessageView(
        icon: Icons.inventory_2_outlined,
        title: 'Aún no hay productos',
      ),
    };
  }
}
