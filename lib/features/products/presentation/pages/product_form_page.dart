import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/widgets/app_primary_button.dart';
import 'package:tienda_al_dia/features/multimedia/presentation/providers/multimedia_provider.dart';
import 'package:tienda_al_dia/features/multimedia/presentation/widgets/product_media_fields.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_category.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_draft.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product_unit.dart';
import 'package:tienda_al_dia/features/products/domain/entities/user_role.dart';
import 'package:tienda_al_dia/features/products/domain/failures/product_failure.dart';
import 'package:tienda_al_dia/features/products/domain/validators/product_field_validators.dart';
import 'package:tienda_al_dia/features/products/presentation/providers/products_provider.dart';
import 'package:tienda_al_dia/features/products/presentation/widgets/product_form_fields.dart';
import 'package:tienda_al_dia/features/products/presentation/widgets/products_message_view.dart';

class ProductFormPage extends ConsumerWidget {
  const ProductFormPage({
    this.productId,
    this.barcodeFieldBuilder,
    this.photoFieldBuilder,
    super.key,
  });

  final String? productId;
  final ProductMediaFieldBuilder? barcodeFieldBuilder;
  final ProductMediaFieldBuilder? photoFieldBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = productId;
    final role = ref.watch(currentUserRoleProvider);
    final categories = ref.watch(productCategoriesProvider);
    final units = ref.watch(productUnitsProvider);
    final product = id == null ? null : ref.watch(productDetailProvider(id));

    final error =
        role.error ?? categories.error ?? units.error ?? product?.error;
    final categoryList = categories.value;
    final unitList = units.value;
    final currentRole = role.value;

    final Widget body;
    if (error != null) {
      body = ProductsMessageView(
        icon: Icons.error_outline,
        title: 'No se pudo cargar el formulario',
        message: error is ProductFailure ? error.message : null,
      );
    } else if (currentRole != null && currentRole != UserRole.owner) {
      body = const ProductsMessageView(
        icon: Icons.lock_outline,
        title: 'Acceso restringido',
        message: 'Solo el propietario puede modificar el catálogo.',
      );
    } else if (currentRole == null ||
        categoryList == null ||
        unitList == null ||
        (id != null && product?.value == null)) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      body = _ProductForm(
        key: ValueKey(id),
        categories: categoryList,
        units: unitList,
        product: product?.value,
        barcodeFieldBuilder: barcodeFieldBuilder,
        photoFieldBuilder: photoFieldBuilder,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(id == null ? 'Nuevo producto' : 'Editar producto'),
      ),
      body: body,
    );
  }
}

class _ProductForm extends ConsumerStatefulWidget {
  const _ProductForm({
    required this.categories,
    required this.units,
    required this.product,
    required this.barcodeFieldBuilder,
    required this.photoFieldBuilder,
    super.key,
  });

  final List<ProductCategory> categories;
  final List<ProductUnit> units;
  final Product? product;
  final ProductMediaFieldBuilder? barcodeFieldBuilder;
  final ProductMediaFieldBuilder? photoFieldBuilder;

  @override
  ConsumerState<_ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends ConsumerState<_ProductForm> {
  static const _defaultMinStock = '5';

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _salePrice;
  late final TextEditingController _minStock;
  String? _categoryId;
  String? _unitId;
  String? _barcode;
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _name = TextEditingController(text: product?.name);
    _description = TextEditingController(text: product?.description);
    _salePrice = TextEditingController(
      text: product == null ? '' : _plain(product.salePrice),
    );
    _minStock = TextEditingController(
      text: product == null ? _defaultMinStock : _plain(product.minStock),
    );
    _categoryId = product?.categoryId;
    _unitId = product?.baseUnitId;
    _barcode = product?.barcode;
    _imagePath = product?.imagePath;
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _salePrice.dispose();
    _minStock.dispose();
    super.dispose();
  }

  static String _plain(double value) => value == value.truncateToDouble()
      ? value.toStringAsFixed(0)
      : value.toString();

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final draft = ProductDraft(
      name: _name.text,
      description: _description.text,
      categoryId: _categoryId ?? '',
      baseUnitId: _unitId ?? '',
      salePrice: ProductFieldValidators.parseNumber(_salePrice.text) ?? 0,
      minStock: ProductFieldValidators.parseNumber(_minStock.text) ?? -1,
      barcode: _barcode,
      imagePath: _imagePath,
    );

    final actions = ref.read(productActionsProvider.notifier);
    final deleteImage = ref.read(deleteProductImageProvider);
    final existing = widget.product;
    final result = existing == null
        ? await actions.create(draft)
        : await actions.updateProduct(existing.id, draft);

    final previousImage = existing?.imagePath;
    if (result.isRight() && previousImage != null && previousImage != _imagePath) {
      await deleteImage(previousImage);
    }

    if (!mounted) return;
    result.fold<void>(
      (failure) =>
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(failure.message))),
      (_) => Navigator.of(context).pop(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final saving = ref.watch(productActionsProvider).isLoading;
    final barcodeBuilder = widget.barcodeFieldBuilder;
    final photoBuilder = widget.photoFieldBuilder;
    final productId = widget.product?.id;
    void onBarcodeChanged(String? value) => setState(() => _barcode = value);
    void onImageChanged(String? value) => setState(() => _imagePath = value);

    return Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.spaceLg),
              child: ProductFormFields(
                nameController: _name,
                descriptionController: _description,
                salePriceController: _salePrice,
                minStockController: _minStock,
                categories: widget.categories,
                units: widget.units,
                categoryId: _categoryId,
                unitId: _unitId,
                onCategoryChanged: (value) =>
                    setState(() => _categoryId = value),
                onUnitChanged: (value) => setState(() => _unitId = value),
                product: widget.product,
                barcodeField:
                    barcodeBuilder?.call(context, _barcode, onBarcodeChanged) ??
                    buildBarcodeField(
                      context,
                      _barcode,
                      onBarcodeChanged,
                      productId: productId,
                    ),
                photoField:
                    photoBuilder?.call(context, _imagePath, onImageChanged) ??
                    buildPhotoField(
                      context,
                      _imagePath,
                      onImageChanged,
                      productId: productId,
                    ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spaceLg),
              child: AppPrimaryButton(
                label: widget.product == null
                    ? 'Crear producto'
                    : 'Guardar cambios',
                isLoading: saving,
                onPressed: _submit,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
