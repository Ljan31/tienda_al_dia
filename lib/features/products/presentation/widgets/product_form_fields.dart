import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/widgets/app_text_field.dart';
import 'package:tienda_al_dia/core/widgets/currency_text.dart';
import 'package:tienda_al_dia/core/widgets/stock_status_badge.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_category.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_unit.dart';
import 'package:tienda_al_dia/features/products/domain/validators/product_field_validators.dart';

typedef ProductMediaFieldBuilder =
    Widget Function(
      BuildContext context,
      String? value,
      ValueChanged<String?> onChanged,
    );

class ProductFormFields extends StatelessWidget {
  const ProductFormFields({
    required this.nameController,
    required this.descriptionController,
    required this.salePriceController,
    required this.minStockController,
    required this.categories,
    required this.units,
    required this.categoryId,
    required this.unitId,
    required this.onCategoryChanged,
    required this.onUnitChanged,
    this.product,
    this.barcodeField,
    this.photoField,
    super.key,
  });

  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final TextEditingController salePriceController;
  final TextEditingController minStockController;
  final List<ProductCategory> categories;
  final List<ProductUnit> units;
  final String? categoryId;
  final String? unitId;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<String?> onUnitChanged;
  final Product? product;
  final Widget? barcodeField;
  final Widget? photoField;

  @override
  Widget build(BuildContext context) {
    final selectedUnit = units.where((u) => u.id == unitId).firstOrNull;
    final allowDecimals = selectedUnit?.allowDecimals ?? false;
    final existing = product;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppTheme.spaceLg,
      children: [
        AppTextField(
          label: 'Nombre',
          controller: nameController,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          validator: ProductFieldValidators.name,
          maxLength: ProductFieldValidators.maxNameLength,
        ),
        AppTextField(
          label: 'Descripción (opcional)',
          controller: descriptionController,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
        ),
        DropdownButtonFormField<String>(
          initialValue: categoryId,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Categoría'),
          items: [
            for (final category in categories)
              DropdownMenuItem(value: category.id, child: Text(category.name)),
          ],
          onChanged: onCategoryChanged,
          validator: (value) =>
              ProductFieldValidators.selection(value, 'Selecciona una categoría.'),
        ),
        DropdownButtonFormField<String>(
          initialValue: unitId,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Unidad base de venta'),
          items: [
            for (final unit in units)
              DropdownMenuItem(
                value: unit.id,
                child: Text('${unit.name} (${unit.abbreviation})'),
              ),
          ],
          onChanged: onUnitChanged,
          validator: (value) => ProductFieldValidators.selection(
            value,
            'Selecciona la unidad base de venta.',
          ),
        ),
        AppTextField.numeric(
          label: 'Precio de venta',
          allowDecimals: true,
          prefixText: 'Bs. ',
          controller: salePriceController,
          textInputAction: TextInputAction.next,
          validator: ProductFieldValidators.salePrice,
        ),
        AppTextField.numeric(
          label: 'Stock mínimo',
          allowDecimals: allowDecimals,
          controller: minStockController,
          textInputAction: TextInputAction.done,
          validator: (value) => ProductFieldValidators.minStock(
            value,
            allowDecimals: allowDecimals,
          ),
        ),
        ?barcodeField,
        ?photoField,
        _ReadOnlyInfo(product: existing),
      ],
    );
  }
}

class _ReadOnlyInfo extends StatelessWidget {
  const _ReadOnlyInfo({required this.product});

  final Product? product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final current = product;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppTheme.spaceSm,
          children: [
            Text('Gestionado por otros módulos', style: theme.textTheme.titleSmall),
            if (current == null)
              Text(
                'El stock inicia en 0. El precio de compra y las existencias '
                'se actualizan desde Compras e Inventario.',
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
              )
            else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Precio de compra',
                    style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                  ),
                  CurrencyText(current.purchasePrice),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Stock actual',
                    style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                  ),
                  StockStatusBadge(
                    stock: current.stock,
                    minStock: current.minStock,
                    unitAbbreviation: current.baseUnitAbbreviation,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
