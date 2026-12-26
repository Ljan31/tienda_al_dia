import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/features/products/presentation/widgets/products_message_view.dart';
import 'package:tienda_al_dia/features/sales/presentation/providers/sales_cart_provider.dart';
import 'package:tienda_al_dia/features/sales/presentation/widgets/sales_cart_item.dart';

class SalesCartSheet extends ConsumerWidget {
  const SalesCartSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) =>
        const FractionallySizedBox(heightFactor: 0.85, child: SalesCartSheet()),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(salesCartControllerProvider);

    if (cart.isEmpty) {
      return const ProductsMessageView(
        icon: Icons.shopping_cart_outlined,
        title: 'El carrito está vacío',
        message: 'Toca un producto para agregarlo.',
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceLg),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Carrito',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              TextButton(
                onPressed: ref.read(salesCartControllerProvider.notifier).clear,
                child: const Text('Vaciar'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(AppTheme.spaceLg),
            itemCount: cart.count,
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppTheme.spaceSm),
            itemBuilder: (_, index) => SalesCartItem(
              key: ValueKey(cart.lines[index].product.id),
              line: cart.lines[index],
            ),
          ),
        ),
      ],
    );
  }
}
