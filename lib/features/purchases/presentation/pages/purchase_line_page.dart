import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/widgets/app_primary_button.dart';
import 'package:tienda_al_dia/core/widgets/app_text_field.dart';
import 'package:tienda_al_dia/core/widgets/product_image_avatar.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/inventory_unit.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';
import 'package:tienda_al_dia/features/products/presentation/widgets/category_icon.dart';
import 'package:tienda_al_dia/features/products/presentation/widgets/products_message_view.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/purchase_line.dart';
import 'package:tienda_al_dia/features/purchases/presentation/providers/purchases_providers.dart';
import 'package:tienda_al_dia/features/purchases/presentation/widgets/purchase_line_card.dart';

class PurchaseLinePage extends ConsumerStatefulWidget {
  const PurchaseLinePage({super.key});

  @override
  ConsumerState<PurchaseLinePage> createState() => _PurchaseLinePageState();
}

class _PurchaseLinePageState extends ConsumerState<PurchaseLinePage> {
  final _packages = TextEditingController();
  final _factor = TextEditingController();
  final _cost = TextEditingController();
  Product? _product;
  InventoryUnit? _unit;
  String _search = '';

  @override
  void dispose() {
    _packages.dispose();
    _factor.dispose();
    _cost.dispose();
    super.dispose();
  }

  void _selectUnit(InventoryUnit unit, InventoryUnit base) {
    final fixed = ref
        .read(calculatePurchaseLineProvider)
        .fixedFactor(unit, base)
        .toNullable();
    setState(() {
      _unit = unit;
      _factor.text = fixed == null
          ? ''
          : fixed == fixed.truncateToDouble()
          ? fixed.toStringAsFixed(0)
          : fixed.toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    final product = _product;
    return Scaffold(
      appBar: AppBar(title: Text(product?.name ?? 'Elegir producto')),
      body: product == null ? _picker() : _form(product),
    );
  }

  Widget _picker() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppTheme.spaceLg),
          child: AppTextField(
            label: 'Buscar por nombre o código',
            onChanged: (value) =>
                setState(() => _search = value.trim().toLowerCase()),
          ),
        ),
        Expanded(
          child: ref
              .watch(purchaseCatalogProvider)
              .when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => const ProductsMessageView(
                  icon: Icons.error_outline,
                  title: 'No se pudo cargar el catálogo',
                ),
                data: (products) {
                  final matches = [
                    for (final p in products)
                      if (p.name.toLowerCase().contains(_search) ||
                          p.barcode?.toLowerCase() == _search)
                        p,
                  ];
                  if (matches.isEmpty) {
                    return const ProductsMessageView(
                      icon: Icons.search_off,
                      title: 'No hay productos para mostrar',
                    );
                  }
                  return ListView.builder(
                    itemCount: matches.length,
                    itemBuilder: (_, index) => ListTile(
                      leading: ProductImageAvatar(
                        relativeImagePath: matches[index].imagePath,
                        categoryIcon: categoryIconFor(
                          matches[index].categoryIconName,
                        ),
                      ),
                      title: Text(matches[index].name),
                      subtitle: Text(
                        'Unidad base: '
                        '${matches[index].baseUnitAbbreviation}',
                      ),
                      onTap: () => setState(() => _product = matches[index]),
                    ),
                  );
                },
              ),
        ),
      ],
    );
  }

  Widget _form(Product product) {
    final theme = Theme.of(context);
    final units = ref.watch(purchaseUnitsProvider).value;
    if (units == null) return const Center(child: CircularProgressIndicator());

    final calculate = ref.watch(calculatePurchaseLineProvider);
    final base = units.firstWhere((u) => u.id == product.baseUnitId);
    final options = [
      for (final unit in units)
        if (calculate.fixedFactor(unit, base).isRight()) unit,
    ];
    final unit = _unit;
    final packages = double.tryParse(_packages.text);
    final factor = double.tryParse(_factor.text);
    final cost = double.tryParse(_cost.text);

    PurchaseLine? line;
    String? error;
    if (unit != null && packages != null && factor != null && cost != null) {
      calculate(
        product: product,
        purchaseUnit: unit,
        baseUnit: base,
        packagesQuantity: packages,
        conversionFactor: factor,
        totalPackageCost: cost,
      ).fold((failure) => error = failure.message, (value) => line = value);
    }
    final preview = line;
    final message = error;
    final isFixed =
        unit != null && calculate.fixedFactor(unit, base).toNullable() != null;

    return ListView(
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      children: [
        DropdownButtonFormField<InventoryUnit>(
          initialValue: unit,
          decoration: const InputDecoration(labelText: 'Unidad de compra'),
          items: [
            for (final option in options)
              DropdownMenuItem(value: option, child: Text(option.name)),
          ],
          onChanged: (value) {
            if (value != null) _selectUnit(value, base);
          },
        ),
        const SizedBox(height: AppTheme.spaceMd),
        AppTextField.numeric(
          label: 'Cantidad comprada',
          allowDecimals: unit?.allowDecimals ?? false,
          controller: _packages,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppTheme.spaceMd),
        AppTextField.numeric(
          label: '${base.name} por cada unidad de compra',
          allowDecimals: true,
          controller: _factor,
          enabled: !isFixed,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppTheme.spaceMd),
        AppTextField.numeric(
          label: 'Costo total del lote',
          prefixText: 'Bs. ',
          allowDecimals: true,
          controller: _cost,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppTheme.spaceMd),
        if (message != null)
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        if (preview != null)
          PurchaseLineCard(
            productName: preview.productName,
            packages: preview.packagesQuantity,
            purchaseUnit: preview.purchaseUnit.name,
            factor: preview.conversionFactor,
            total: preview.totalBaseQuantity,
            baseUnit: preview.baseUnit.abbreviation,
            cost: preview.totalPackageCost,
            unitCost: preview.unitCost,
          ),
        const SizedBox(height: AppTheme.spaceMd),
        AppPrimaryButton(
          label: 'Agregar a la compra',
          useSecondaryColor: true,
          onPressed: preview == null
              ? null
              : () => Navigator.of(context).pop(preview),
        ),
      ],
    );
  }
}
