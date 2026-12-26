import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/app/home/dashboard/presentation/dashboard_page.dart';
import 'package:tienda_al_dia/app/home/home_providers.dart';
import 'package:tienda_al_dia/app/home/stock_overview.dart';
import 'package:tienda_al_dia/app/session/app_user.dart';
import 'package:tienda_al_dia/app/session/session_providers.dart';
import 'package:tienda_al_dia/app/shell/shell_providers.dart';
import 'package:tienda_al_dia/core/theme/app_colors.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/theme/app_typography.dart';
import 'package:tienda_al_dia/core/widgets/app_primary_button.dart';
import 'package:tienda_al_dia/core/widgets/stock_status_badge.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';
import 'package:tienda_al_dia/features/products/domain/failures/product_failure.dart';
import 'package:tienda_al_dia/features/products/presentation/pages/product_detail_page.dart';
import 'package:tienda_al_dia/features/products/presentation/pages/product_form_page.dart';
import 'package:tienda_al_dia/features/products/presentation/widgets/products_message_view.dart';
import 'package:tienda_al_dia/features/purchases/presentation/pages/purchases_page.dart';
import 'package:tienda_al_dia/features/sales/presentation/pages/sales_page.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  static const _attentionLimit = 5;

  void _openInventory(WidgetRef ref, InventoryFilter filter) {
    ref.read(inventoryFilterControllerProvider.notifier).select(filter);
    ref.read(shellTabControllerProvider.notifier).select(AppTab.inventory);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentAppUserProvider);
    final overview = ref.watch(stockOverviewProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('TiendaAlDía')),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        children: [
          if (user != null) _UserCard(user: user),
          const SizedBox(height: AppTheme.spaceLg),
          Row(
            spacing: AppTheme.spaceMd,
            children: [
              Expanded(
                child: _QuickAccess(
                  icon: Icons.category_outlined,
                  label: 'Catálogo',
                  onTap: () => ref
                      .read(shellTabControllerProvider.notifier)
                      .select(AppTab.products),
                ),
              ),
              Expanded(
                child: _QuickAccess(
                  icon: Icons.inventory_2_outlined,
                  label: 'Inventario',
                  onTap: () => _openInventory(ref, InventoryFilter.all),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceLg),

          AppPrimaryButton(
            label: 'Nueva venta',
            icon: Icons.point_of_sale_outlined,
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const SalesPage())),
          ),

          if (user?.isOwner ?? false) ...[
            const SizedBox(height: AppTheme.spaceMd),
            AppPrimaryButton(
              label: 'Compras',
              icon: Icons.shopping_cart_outlined,
              useSecondaryColor: true,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const PurchasesPage()),
              ),
            ),
            const SizedBox(height: AppTheme.spaceMd),
            AppPrimaryButton(
              label: 'Resumen de caja',
              icon: Icons.analytics_outlined,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const DashboardPage()),
              ),
            ),
          ],

          const SizedBox(height: AppTheme.spaceLg),
          Text('Resumen del catálogo', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppTheme.spaceMd),
          overview.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(AppTheme.spaceLg),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => ProductsMessageView(
              icon: Icons.error_outline,
              title: 'No se pudo cargar el resumen',
              message: error is ProductFailure ? error.message : null,
            ),
            data: (data) => _Summary(
              overview: data,
              isOwner: user?.isOwner ?? false,
              attentionLimit: _attentionLimit,
              onOpenInventory: (filter) => _openInventory(ref, filter),
            ),
          ),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        child: Row(
          spacing: AppTheme.spaceMd,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: EdgeInsets.all(AppTheme.spaceMd),
                child: Icon(Icons.person_outline, color: AppColors.primaryDark),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppTheme.spaceXs,
                children: [
                  Text(
                    user.name,
                    style: theme.textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.secondaryLight,
                      borderRadius: BorderRadius.circular(AppTheme.pillRadius),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spaceMd,
                        vertical: AppTheme.spaceXs,
                      ),
                      child: Text(
                        user.roleLabel,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.secondaryDark,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAccess extends StatelessWidget {
  const _QuickAccess({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spaceLg),
          child: Column(
            spacing: AppTheme.spaceSm,
            children: [
              Icon(
                icon,
                size: AppTheme.avatarSize * 0.7,
                color: AppColors.primary,
              ),
              Text(label, style: Theme.of(context).textTheme.titleSmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.overview,
    required this.isOwner,
    required this.attentionLimit,
    required this.onOpenInventory,
  });

  final StockOverview overview;
  final bool isOwner;
  final int attentionLimit;
  final ValueChanged<InventoryFilter> onOpenInventory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (overview.total == 0) {
      return Column(
        spacing: AppTheme.spaceLg,
        children: [
          const ProductsMessageView(
            icon: Icons.inventory_2_outlined,
            title: 'Aún no hay productos',
            message: 'Cuando registres productos verás aquí su resumen.',
          ),
          if (isOwner)
            AppPrimaryButton(
              label: 'Agregar producto',
              icon: Icons.add,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ProductFormPage(),
                ),
              ),
            ),
        ],
      );
    }

    final attention = overview.needingAttention;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppTheme.spaceMd,
      children: [
        Row(
          spacing: AppTheme.spaceSm,
          children: [
            Expanded(
              child: _Metric(
                label: 'Productos activos',
                value: overview.total,
                background: AppColors.primaryLight,
                foreground: AppColors.primaryDark,
                onTap: () => onOpenInventory(InventoryFilter.all),
              ),
            ),
            Expanded(
              child: _Metric(
                label: 'Stock bajo',
                value: overview.low.length,
                background: AppColors.stockLowBackground,
                foreground: AppColors.stockLowText,
                onTap: () => onOpenInventory(InventoryFilter.low),
              ),
            ),
            Expanded(
              child: _Metric(
                label: 'Agotados',
                value: overview.out.length,
                background: AppColors.stockOutBackground,
                foreground: AppColors.stockOutText,
                onTap: () => onOpenInventory(InventoryFilter.out),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceSm),
        Text('Requieren atención', style: theme.textTheme.titleMedium),
        if (attention.isEmpty)
          Text(
            'Todo el stock está por encima del mínimo.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
        else
          for (final product in attention.take(attentionLimit))
            _AttentionTile(product: product),
        if (attention.length > attentionLimit)
          TextButton(
            onPressed: () => onOpenInventory(
              overview.out.isEmpty ? InventoryFilter.low : InventoryFilter.all,
            ),
            child: Text('Ver los ${attention.length}'),
          ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final int value;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      button: true,
      label: '$label: $value',
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spaceMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppTheme.spaceXs,
              children: [
                Text(
                  '$value',
                  style: AppTypography.numeric(
                    theme.textTheme.headlineMedium?.copyWith(color: foreground),
                  ),
                ),
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AttentionTile extends StatelessWidget {
  const _AttentionTile({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ProductDetailPage(productId: product.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spaceMd),
          child: Row(
            spacing: AppTheme.spaceMd,
            children: [
              Expanded(
                child: Text(
                  product.name,
                  style: theme.textTheme.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              StockStatusBadge(
                stock: product.stock,
                minStock: product.minStock,
                unitAbbreviation: product.baseUnitAbbreviation,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
