import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/widgets/app_text_field.dart';

class SalesSearchBar extends StatefulWidget {
  const SalesSearchBar({
    required this.onChanged,
    required this.onScan,
    super.key,
  });

  final ValueChanged<String> onChanged;
  final VoidCallback onScan;

  @override
  State<SalesSearchBar> createState() => _SalesSearchBarState();
}

class _SalesSearchBarState extends State<SalesSearchBar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    widget.onChanged(value);
    setState(() {});
  }

  void _clear() {
    _controller.clear();
    _onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final hasText = _controller.text.isNotEmpty;

    return AppTextField(
      label: 'Buscar producto',
      hint: 'Nombre o código de barras',
      controller: _controller,
      onChanged: _onChanged,
      textInputAction: TextInputAction.search,
      suffixIcon: hasText ? Icons.close : Icons.qr_code_scanner,
      suffixTooltip: hasText ? 'Limpiar búsqueda' : 'Escanear código',
      onSuffixPressed: hasText ? _clear : widget.onScan,
    );
  }
}
