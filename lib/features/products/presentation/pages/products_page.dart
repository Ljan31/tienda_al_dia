import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/widgets/app_primary_button.dart';
import 'package:tienda_al_dia/features/products/domain/entities/user_role.dart';
import 'package:tienda_al_dia/features/products/domain/failures/product_failure.dart';
import 'package:tienda_al_dia/features/products/presentation/pages/product_detail_page.dart';
import 'package:tienda_al_dia/features/products/presentation/pages/product_form_page.dart';
import 'package:tienda_al_dia/features/products/presentation/providers/products_provider.dart';
import 'package:tienda_al_dia/features/products/presentation/widgets/product_card.dart';
import 'package:tienda_al_dia/features/products/presentation/widgets/product_category_filter.dart';
import 'package:tienda_al_dia/features/products/presentation/widgets/product_search_bar.dart';
import 'package:tienda_al_dia/features/products/presentation/widgets/products_message_view.dart';

class ProductsPage extends ConsumerWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider);
    final filter = ref.watch(productsFilterControllerProvider);
    final isOwner = ref.watch(currentUserRoleProvider).value == UserRole.owner;
    final controller = ref.read(productsFilterControllerProvider.notifier);
    final hasFilter = filter.query.isNotEmpty || filter.categoryId != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Productos')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.spaceLg,
              AppTheme.spaceLg,
              AppTheme.spaceLg,
              AppTheme.spaceSm,
            ),
            child: ProductSearchBar(onChanged: controller.search),
          ),
          const ProductCategoryFilter(),
          Expanded(
            child: products.when(
              skipLoadingOnReload: true,
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => ProductsMessageView(
                icon: Icons.error_outline,
                title: 'No se pudo cargar el catálogo',
                message: error is ProductFailure ? error.message : null,
              ),
              data: (items) {
                if (items.isEmpty) {
                  return hasFilter
                      ? const ProductsMessageView(
                          icon: Icons.search_off,
                          title: 'Sin coincidencias',
                          message:
                              'Prueba con otro nombre o quita los filtros.',
                        )
                      : const ProductsMessageView(
                          icon: Icons.inventory_2_outlined,
                          title: 'Aún no hay productos',
                          message: 'Los productos que registres aparecerán aquí.',
                        );
                }
                return ListView.separated(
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
                          builder: (_) => ProductDetailPage(productId: product.id),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: isOwner
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spaceLg),
                child: AppPrimaryButton(
                  label: 'Nuevo producto',
                  icon: Icons.add,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ProductFormPage(),
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
