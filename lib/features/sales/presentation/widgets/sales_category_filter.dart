import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/features/products/presentation/providers/products_provider.dart';
import 'package:tienda_al_dia/features/sales/presentation/providers/pos_catalog_provider.dart';

class SalesCategoryFilter extends ConsumerWidget {
  const SalesCategoryFilter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(productCategoriesProvider).value ?? const [];
    final selected = ref.watch(posFilterControllerProvider).categoryId;
    final controller = ref.read(posFilterControllerProvider.notifier);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceLg),
      child: Row(
        spacing: AppTheme.spaceSm,
        children: [
          ChoiceChip(
            label: const Text('Todas'),
            selected: selected == null,
            onSelected: (_) => controller.selectCategory(null),
          ),
          for (final category in categories)
            ChoiceChip(
              label: Text(category.name),
              selected: selected == category.id,
              onSelected: (value) =>
                  controller.selectCategory(value ? category.id : null),
            ),
        ],
      ),
    );
  }
}
