import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/widgets/currency_text.dart';
import 'package:tienda_al_dia/core/widgets/product_image_avatar.dart';
import 'package:tienda_al_dia/core/widgets/stock_status_badge.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';
import 'package:tienda_al_dia/features/products/presentation/widgets/category_icon.dart';

class ProductSalesCard extends StatelessWidget {
  const ProductSalesCard({
    required this.product,
    required this.onAdd,
    super.key,
  });

  final Product product;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final soldOut = product.stock <= 0;

    return Card(
      child: InkWell(
        onTap: soldOut ? null : onAdd,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spaceMd),
          child: Row(
            spacing: AppTheme.spaceMd,
            children: [
              ProductImageAvatar(
                relativeImagePath: product.imagePath,
                categoryIcon: categoryIconFor(product.categoryIconName),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppTheme.spaceXs,
                  children: [
                    Text(
                      product.name,
                      style: theme.textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(product.categoryName, style: muted),
                    StockStatusBadge(
                      stock: product.stock,
                      minStock: product.minStock,
                      unitAbbreviation: product.baseUnitAbbreviation,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: AppTheme.spaceXs,
                children: [
                  CurrencyText(product.salePrice),
                  Text('por ${product.baseUnitAbbreviation}', style: muted),
                  Icon(
                    soldOut ? Icons.block : Icons.add_circle,
                    color: soldOut
                        ? theme.disabledColor
                        : theme.colorScheme.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
