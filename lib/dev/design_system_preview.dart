// Pantalla temporal. Ejecutar con:
// flutter run -t lib/dev/design_system_preview.dart

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/widgets/app_primary_button.dart';
import 'package:tienda_al_dia/core/widgets/app_text_field.dart';
import 'package:tienda_al_dia/core/widgets/currency_text.dart';
import 'package:tienda_al_dia/core/widgets/product_image_avatar.dart';
import 'package:tienda_al_dia/core/widgets/stock_status_badge.dart';

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;
  runApp(
    MaterialApp(
      title: 'Design System',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const DesignSystemPreview(),
    ),
  );
}

/// Catálogo temporal de los widgets compartidos.
class DesignSystemPreview extends StatefulWidget {
  /// Crea un [DesignSystemPreview].
  const new({super.key});

  @override
  State<DesignSystemPreview> createState() => _DesignSystemPreviewState();
}

class _DesignSystemPreviewState extends State<DesignSystemPreview> {
  static const _sampleName = 'muestra.png';
  static const _samplePng =
      'iVBORw0KGgoAAAANSUhEUgAAAGAAAABgCAIAAABt+uBvAAAA/UlEQVR42u3cwQ0C'
      'MRADQEs8qZSmkCiSPx0gUJLL7d5IrmCeWTu5PV7yJUEACBAgQIAAAQIkgAABAgQI'
      'ECBAAqgE0Pt5/z0XAvrLZbtUqrjskkpRncOMUpTmMKZU11ltlOo0q5nSRmeRUTrp'
      'rDBKM53pRumnM9cI0FFAp9KZaJSuOrOMAK0HOq3OFKP01hk3AgRoI1AJnUEjQIB2'
      'ARXSGTECBAgQIECAAAECBAgQIECAAF0HyHsQIECuGs4+gKoDuc1rdwDSMNNRVOLs'
      'AaQnrWlvq2HtYy9mcdhpcWizavVsN+/nBX93AAIECBAgQIAEECBAgAABAgRIAAGa'
      'lQ8/tQ2e9vUzAAAAAABJRU5ErkJggg==';

  final _formKey = GlobalKey<FormState>();
  final Future<Directory> _directory = _createSampleDirectory();
  Timer? _timer;
  bool _isLoading = false;

  static Future<Directory> _createSampleDirectory() async {
    final directory = await Directory.systemTemp.createTemp('ds_preview');
    await File(p.join(directory.path, _sampleName))
        .writeAsBytes(base64Decode(_samplePng));
    return directory;
  }

  Future<Directory> _resolveDirectory() => _directory;

  void _simulateLoading() {
    setState(() => _isLoading = true);
    _timer = Timer(const Duration(seconds: 2), () {
      setState(() => _isLoading = false);
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String? _required(String? value) =>
      value == null || value.isEmpty ? 'Este campo es obligatorio' : null;

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(
      _directory.then((directory) => directory.delete(recursive: true)),
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Design System')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.spaceLg),
          children: [
            _Section(
              title: '1. AppPrimaryButton',
              children: [
                AppPrimaryButton(
                  label: _isLoading ? 'Cobrando' : 'Cobrar (toca para cargar)',
                  icon: Icons.point_of_sale,
                  isLoading: _isLoading,
                  onPressed: _simulateLoading,
                ),
                AppPrimaryButton(
                  label: 'Registrar compra',
                  icon: Icons.add_shopping_cart,
                  useSecondaryColor: true,
                  onPressed: () => _showMessage('Compra'),
                ),
                const AppPrimaryButton(label: 'Deshabilitado', onPressed: null),
              ],
            ),
            _Section(
              title: '2. AppTextField',
              children: [
                Form(
                  key: _formKey,
                  child: Column(
                    spacing: AppTheme.spaceMd,
                    children: [
                      AppTextField(
                        label: 'Nombre del producto',
                        hint: 'Ej. Arroz grano de oro',
                        validator: _required,
                      ),
                      AppTextField(
                        label: 'Código de barras',
                        suffixIcon: Icons.qr_code_scanner,
                        suffixTooltip: 'Escanear',
                        onSuffixPressed: () => _showMessage('Abrir escáner'),
                      ),
                      AppTextField.numeric(
                        label: 'Precio de venta',
                        hint: '0.00',
                        prefixText: 'Bs.',
                        allowDecimals: true,
                        validator: _required,
                      ),
                      const AppTextField.numeric(
                        label: 'Cantidad (solo enteros)',
                        hint: '0',
                      ),
                    ],
                  ),
                ),
                AppPrimaryButton(
                  label: 'Probar validación',
                  onPressed: () => _formKey.currentState?.validate(),
                ),
              ],
            ),
            const _Section(
              title: '3. StockStatusBadge',
              children: [
                StockStatusBadge(
                  stock: 24,
                  minStock: 6,
                  unitAbbreviation: 'und',
                ),
                StockStatusBadge(
                  stock: 2.5,
                  minStock: 5,
                  unitAbbreviation: 'kg',
                ),
                StockStatusBadge(
                  stock: 0,
                  minStock: 3,
                  unitAbbreviation: 'bot',
                ),
              ],
            ),
            _Section(
              title: '4. ProductImageAvatar',
              children: [
                Wrap(
                  spacing: AppTheme.spaceLg,
                  runSpacing: AppTheme.spaceMd,
                  children: [
                    _Labeled(
                      label: 'Con foto',
                      child: ProductImageAvatar(
                        relativeImagePath: _sampleName,
                        categoryIcon: Icons.local_drink,
                        documentsDirectory: _resolveDirectory,
                      ),
                    ),
                    const _Labeled(
                      label: 'Sin foto',
                      child: ProductImageAvatar(
                        relativeImagePath: null,
                        categoryIcon: Icons.local_drink,
                      ),
                    ),
                    _Labeled(
                      label: 'No existe',
                      child: ProductImageAvatar(
                        relativeImagePath: 'no_existe.jpg',
                        categoryIcon: Icons.cleaning_services,
                        documentsDirectory: _resolveDirectory,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            _Section(
              title: '5. CurrencyText',
              children: [
                CurrencyText(1250.5, style: textTheme.headlineMedium),
                const CurrencyText(12.5),
                CurrencyText(0, style: textTheme.bodyLarge),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const new({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spaceLg),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spaceLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppTheme.spaceMd,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _Labeled extends StatelessWidget {
  const new({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppTheme.spaceXs,
      children: [
        child,
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
