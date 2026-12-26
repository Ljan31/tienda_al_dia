import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/widgets/currency_text.dart';
import 'package:tienda_al_dia/features/products/presentation/widgets/products_message_view.dart';
import 'package:tienda_al_dia/features/purchases/presentation/providers/purchases_providers.dart';
import 'package:tienda_al_dia/features/purchases/presentation/widgets/purchase_line_card.dart';

class PurchaseDetailPage extends ConsumerWidget {
  const PurchaseDetailPage({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de compra')),
      body: ref
          .watch(purchaseDetailProvider(id))
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => const ProductsMessageView(
              icon: Icons.error_outline,
              title: 'No se pudo cargar la compra',
            ),
            data: (purchase) => ListView(
              padding: const EdgeInsets.all(AppTheme.spaceLg),
              children: [
                Text(
                  purchase.supplierName ?? 'Sin proveedor',
                  style: theme.textTheme.titleLarge,
                ),
                Text(
                  '${DateFormat('dd/MM/yyyy HH:mm').format(purchase.createdAt)}'
                  ' · Registrada por ${purchase.userName}',
                ),
                CurrencyText(
                  purchase.totalCost,
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: AppTheme.spaceMd),
                for (final item in purchase.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppTheme.spaceSm),
                    child: PurchaseLineCard(
                      productName: item.productName,
                      packages: item.packagesQuantity,
                      purchaseUnit: item.purchaseUnitName,
                      factor: item.conversionFactor,
                      total: item.totalBaseQuantity,
                      baseUnit: item.baseUnitAbbreviation,
                      cost: item.totalPackageCost,
                      unitCost: item.calculatedUnitCost,
                    ),
                  ),
              ],
            ),
          ),
    );
  }
}
