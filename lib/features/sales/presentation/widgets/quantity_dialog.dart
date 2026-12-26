import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/widgets/app_primary_button.dart';
import 'package:tienda_al_dia/core/widgets/app_text_field.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';

/// Pide una cantidad y la devuelve solo cuando [submit] no informa un error.
Future<void> showQuantityDialog(
  BuildContext context, {
  required Product product,
  required String? Function(double quantity) submit,
  String initialValue = '',
}) => showDialog<void>(
  context: context,
  builder: (_) => _QuantityDialog(
    product: product,
    submit: submit,
    initialValue: initialValue,
  ),
);

class _QuantityDialog extends StatefulWidget {
  const _QuantityDialog({
    required this.product,
    required this.submit,
    required this.initialValue,
  });

  final Product product;
  final String? Function(double quantity) submit;
  final String initialValue;

  @override
  State<_QuantityDialog> createState() => _QuantityDialogState();
}

class _QuantityDialogState extends State<_QuantityDialog> {
  late final _controller = TextEditingController(text: widget.initialValue);
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirm() {
    final quantity = double.tryParse(_controller.text);
    final error = quantity == null
        ? 'Ingresa una cantidad válida.'
        : widget.submit(quantity);
    if (error == null) {
      Navigator.of(context).pop();
    } else {
      setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = _error;

    return AlertDialog(
      scrollable: true,
      title: Text(widget.product.name),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField.numeric(
            label: 'Cantidad (${widget.product.baseUnitAbbreviation})',
            allowDecimals: widget.product.allowDecimals,
            controller: _controller,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _confirm(),
          ),
          if (error != null)
            Text(
              error,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        AppPrimaryButton(label: 'Aceptar', expand: false, onPressed: _confirm),
      ],
    );
  }
}
