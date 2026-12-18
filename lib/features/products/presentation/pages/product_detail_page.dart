import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_colors.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/theme/app_typography.dart';
import 'package:tienda_al_dia/core/widgets/app_primary_button.dart';
import 'package:tienda_al_dia/core/widgets/currency_text.dart';
import 'package:tienda_al_dia/core/widgets/product_image_avatar.dart';
import 'package:tienda_al_dia/core/widgets/stock_status_badge.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';
import 'package:tienda_al_dia/features/products/domain/entities/user_role.dart';
import 'package:tienda_al_dia/features/products/domain/failures/product_failure.dart';
import 'package:tienda_al_dia/features/products/presentation/pages/product_form_page.dart';
import 'package:tienda_al_dia/features/products/presentation/providers/products_provider.dart';
import 'package:tienda_al_dia/features/products/presentation/widgets/category_icon.dart';
import 'package:tienda_al_dia/features/products/presentation/widgets/products_message_view.dart';

class ProductDetailPage extends ConsumerWidget {
  const ProductDetailPage({required this.productId, super.key});

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref.watch(productDetailProvider(productId));
    final isOwner = ref.watch(currentUserRoleProvider).value == UserRole.owner;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del producto')),
      body: product.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ProductsMessageView(
          icon: Icons.error_outline,
          title: 'No se pudo cargar el producto',
          message: error is ProductFailure ? error.message : null,
        ),
        data: (item) => _Content(product: item, isOwner: isOwner),
      ),
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({required this.product, required this.isOwner});

  final Product product;
  final bool isOwner;

  static String _quantity(double value) {
    final rounded = (value * 100).roundToDouble() / 100;
    return rounded == rounded.truncateToDouble()
        ? rounded.toStringAsFixed(0)
        : rounded.toStringAsFixed(2);
  }

  Future<void> _confirmDeactivate(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Desactivar producto?'),
        content: Text(
          '"${product.name}" dejará de aparecer en el catálogo. '
          'Su historial de ventas y compras se conserva.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Desactivar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final result = await ref
        .read(productActionsProvider.notifier)
        .deactivate(product.id);
    if (!context.mounted) return;
    result.fold<void>(
      (failure) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failure.message))),
      (_) => Navigator.of(context).pop(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final description = product.description;
    final barcode = product.barcode;
    final busy = ref.watch(productActionsProvider).isLoading;

    return ListView(
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppTheme.spaceMd,
          children: [
            Row(
              spacing: AppTheme.spaceLg,
              children: [
                ProductImageAvatar(
                  relativeImagePath: product.imagePath,
                  categoryIcon: categoryIconFor(product.categoryIconName),
                  size: 96,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppTheme.spaceXs,
                    children: [
                      Text(product.name, style: theme.textTheme.headlineSmall),
                      Text(
                        product.categoryName,
                        style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (!product.isActive)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.stockLowBackground,
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.spaceMd),
                  child: Text(
                    'Producto desactivado',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppColors.stockLowText,
                    ),
                  ),
                ),
              ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spaceLg),
                child: Column(
                  spacing: AppTheme.spaceMd,
                  children: [
                    _Row(
                      label: 'Precio de venta',
                      value: CurrencyText(
                        product.salePrice,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    if (isOwner)
                      _Row(
                        label: 'Precio de compra',
                        value: CurrencyText(product.purchasePrice),
                      ),
                    _Row(
                      label: 'Stock',
                      value: StockStatusBadge(
                        stock: product.stock,
                        minStock: product.minStock,
                        unitAbbreviation: product.baseUnitAbbreviation,
                      ),
                    ),
                    _Row(
                      label: 'Stock mínimo',
                      value: Text(
                        '${_quantity(product.minStock)} '
                        '${product.baseUnitAbbreviation}',
                        style: AppTypography.numeric(theme.textTheme.titleSmall),
                      ),
                    ),
                    _Row(
                      label: 'Unidad base',
                      value: Text(
                        product.baseUnitAbbreviation,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    if (barcode != null)
                      _Row(
                        label: 'Código de barras',
                        value: Text(
                          barcode,
                          style: AppTypography.numeric(theme.textTheme.titleSmall),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (description != null)
              Text(description, style: theme.textTheme.bodyLarge),
            if (isOwner && product.isActive) ...[
              AppPrimaryButton(
                label: 'Editar producto',
                icon: Icons.edit_outlined,
                useSecondaryColor: true,
                onPressed: busy
                    ? null
                    : () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ProductFormPage(productId: product.id),
                        ),
                      ),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(64, AppTheme.buttonHeight),
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                ),
                onPressed: busy ? null : () => _confirmDeactivate(context, ref),
                icon: const Icon(Icons.block, size: AppTheme.iconSize),
                label: const Text('Desactivar producto'),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      spacing: AppTheme.spaceMd,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Flexible(child: value),
      ],
    );
  }
}
