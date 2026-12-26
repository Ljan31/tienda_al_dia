import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';
import 'package:tienda_al_dia/features/products/presentation/widgets/products_message_view.dart';
import 'package:tienda_al_dia/features/multimedia/presentation/pages/barcode_scanner_page.dart';
import 'package:tienda_al_dia/features/sales/presentation/pages/checkout_page.dart';
import 'package:tienda_al_dia/features/sales/presentation/providers/pos_catalog_provider.dart';
import 'package:tienda_al_dia/features/sales/presentation/providers/sales_cart_provider.dart';
import 'package:tienda_al_dia/features/sales/presentation/widgets/product_sales_card.dart';
import 'package:tienda_al_dia/features/sales/presentation/widgets/quantity_dialog.dart';
import 'package:tienda_al_dia/features/sales/presentation/widgets/sales_cart.dart';
import 'package:tienda_al_dia/features/sales/presentation/widgets/sales_category_filter.dart';
import 'package:tienda_al_dia/features/sales/presentation/widgets/sales_search_bar.dart';
import 'package:tienda_al_dia/features/sales/presentation/widgets/sales_summary.dart';

class SalesPage extends ConsumerWidget {
  const SalesPage({super.key});

  void _notify(BuildContext context, String message) =>
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));

  void _add(BuildContext context, WidgetRef ref, Product product) {
    final controller = ref.read(salesCartControllerProvider.notifier);
    String? submit(double quantity) => controller
        .add(product, quantity)
        .fold((failure) => failure.message, (_) => null);

    if (product.allowDecimals) {
      showQuantityDialog(context, product: product, submit: submit);
      return;
    }
    _notify(context, submit(1) ?? '${product.name} agregado.');
  }

  Future<void> _scan(BuildContext context, WidgetRef ref) async {
    final code = await BarcodeScannerPage.open(context);
    if (code == null || !context.mounted) return;

    final catalog = ref.read(posCatalogProvider).value ?? const <Product>[];
    final product = catalog.where((p) => p.barcode == code).firstOrNull;
    if (product == null) {
      _notify(context, 'Ningún producto tiene el código $code.');
    } else {
      _add(context, ref, product);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(posVisibleProductsProvider);
    final cart = ref.watch(salesCartControllerProvider);
    final filter = ref.watch(posFilterControllerProvider);
    final hasFilter = filter.query.isNotEmpty || filter.categoryId != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva venta'),
        actions: [
          IconButton(
            tooltip: 'Ver carrito',
            onPressed: () => SalesCartSheet.show(context),
            icon: Badge.count(
              count: cart.count,
              isLabelVisible: !cart.isEmpty,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.spaceLg),
            child: SalesSearchBar(
              onChanged: ref.read(posFilterControllerProvider.notifier).search,
              onScan: () => _scan(context, ref),
            ),
          ),
          const SalesCategoryFilter(),
          Expanded(
            child: products.when(
              skipLoadingOnReload: true,
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => SingleChildScrollView(
                child: Column(
                  children: [
                    const ProductsMessageView(
                      icon: Icons.error_outline,
                      title: 'No se pudo cargar el catálogo',
                    ),
                    TextButton(
                      onPressed: () => ref.invalidate(posCatalogProvider),
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return SingleChildScrollView(
                    child: ProductsMessageView(
                      icon: hasFilter
                          ? Icons.search_off
                          : Icons.inventory_2_outlined,
                      title: hasFilter
                          ? 'Sin resultados'
                          : 'Aún no hay productos',
                      message: hasFilter
                          ? 'Prueba con otro nombre o categoría.'
                          : 'Registra productos para empezar a vender.',
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(AppTheme.spaceLg),
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppTheme.spaceSm),
                  itemBuilder: (context, index) => ProductSalesCard(
                    product: items[index],
                    onAdd: () => _add(context, ref, items[index]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: SalesSummary(
        cart: cart,
        onOpenCart: () => SalesCartSheet.show(context),
        onCheckout: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const CheckoutPage())),
      ),
    );
  }
}
