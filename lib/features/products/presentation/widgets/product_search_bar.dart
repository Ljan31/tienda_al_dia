import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/widgets/app_text_field.dart';

class ProductSearchBar extends StatefulWidget {
  const ProductSearchBar({required this.onChanged, super.key});

  final ValueChanged<String> onChanged;

  @override
  State<ProductSearchBar> createState() => _ProductSearchBarState();
}

class _ProductSearchBarState extends State<ProductSearchBar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
    setState(() {});
  }

  void _onChanged(String value) {
    widget.onChanged(value);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final hasText = _controller.text.isNotEmpty;

    return AppTextField(
      label: 'Buscar producto',
      hint: 'Nombre del producto',
      controller: _controller,
      onChanged: _onChanged,
      textInputAction: TextInputAction.search,
      suffixIcon: hasText ? Icons.close : Icons.search,
      suffixTooltip: hasText ? 'Limpiar búsqueda' : null,
      onSuffixPressed: hasText ? _clear : null,
    );
  }
}
