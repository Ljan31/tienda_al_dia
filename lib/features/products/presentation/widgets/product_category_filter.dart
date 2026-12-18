import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/features/products/presentation/providers/products_provider.dart';

class ProductCategoryFilter extends ConsumerWidget {
  const ProductCategoryFilter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(productCategoriesProvider).value ?? const [];
    final selectedId = ref.watch(productsFilterControllerProvider).categoryId;
    final controller = ref.read(productsFilterControllerProvider.notifier);

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceLg),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: AppTheme.spaceSm),
            child: ChoiceChip(
              label: const Text('Todas'),
              selected: selectedId == null,
              onSelected: (_) => controller.selectCategory(null),
            ),
          ),
          for (final category in categories)
            Padding(
              padding: const EdgeInsets.only(right: AppTheme.spaceSm),
              child: ChoiceChip(
                label: Text(category.name),
                selected: selectedId == category.id,
                onSelected: (selected) =>
                    controller.selectCategory(selected ? category.id : null),
              ),
            ),
        ],
      ),
    );
  }
}
