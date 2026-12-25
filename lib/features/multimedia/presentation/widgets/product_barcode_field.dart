import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_theme.dart';
import 'package:tienda_al_dia/core/widgets/app_text_field.dart';
import 'package:tienda_al_dia/features/multimedia/domain/failures/multimedia_failure.dart';
import 'package:tienda_al_dia/features/multimedia/presentation/pages/barcode_scanner_page.dart';
import 'package:tienda_al_dia/features/multimedia/presentation/providers/multimedia_provider.dart';

/// Campo de código de barras con ingreso manual, escáner y verificación de
/// duplicados. Solo propaga a [onChanged] códigos válidos y libres; en caso
/// contrario propaga `null` y bloquea el guardado mediante el validador.
class ProductBarcodeField extends ConsumerStatefulWidget {
  const ProductBarcodeField({
    required this.initialValue,
    required this.onChanged,
    this.productId,
    super.key,
  });

  final String? initialValue;
  final String? productId;
  final ValueChanged<String?> onChanged;

  @override
  ConsumerState<ProductBarcodeField> createState() =>
      _ProductBarcodeFieldState();
}

class _ProductBarcodeFieldState extends ConsumerState<ProductBarcodeField> {
  static const _debounce = Duration(milliseconds: 400);

  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );
  Timer? _timer;
  int _checkId = 0;
  bool _verifying = false;
  String? _duplicateMessage;

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  String? _formatError(String? raw) {
    final text = (raw ?? '').trim();
    if (text.isEmpty) return null;
    return ref
        .read(validateBarcodeProvider)
        .format(text)
        .fold((failure) => failure.message, (_) => null);
  }

  String? _validator(String? raw) {
    final formatError = _formatError(raw);
    if (formatError != null) return formatError;
    if (_verifying) return 'Verificando el código…';
    return _duplicateMessage == null
        ? null
        : 'Cambia o quita el código para guardar.';
  }

  void _onTextChanged(String raw) {
    _timer?.cancel();
    final text = raw.trim();
    final checkId = ++_checkId;

    _verifying = false;
    if (_duplicateMessage != null) setState(() => _duplicateMessage = null);
    if (text.isEmpty || _formatError(text) != null) {
      widget.onChanged(null);
      return;
    }
    _verifying = true;
    _timer = Timer(_debounce, () => _verify(text, checkId));
  }

  Future<void> _verify(String text, int checkId) async {
    final result = await ref.read(validateBarcodeProvider)(
      text,
      currentProductId: widget.productId,
    );
    if (!mounted || checkId != _checkId) return;
    _verifying = false;

    result.fold(
      (failure) {
        widget.onChanged(null);
        if (failure is DuplicateBarcodeFailure ||
            failure is BarcodeLookupFailure) {
          setState(() => _duplicateMessage = failure.message);
        }
      },
      (code) {
        setState(() => _duplicateMessage = null);
        widget.onChanged(code);
      },
    );
  }

  Future<void> _scan() async {
    final code = await BarcodeScannerPage.open(context);
    if (code == null || !mounted) return;
    _controller.text = code;
    _timer?.cancel();
    final checkId = ++_checkId;
    _verifying = true;
    await _verify(code, checkId);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = _duplicateMessage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppTheme.spaceSm,
      children: [
        AppTextField(
          label: 'Código de barras (opcional)',
          controller: _controller,
          validator: _validator,
          onChanged: _onTextChanged,
          textInputAction: TextInputAction.next,
          suffixIcon: Icons.qr_code_scanner,
          onSuffixPressed: _scan,
          suffixTooltip: 'Escanear código',
        ),
        if (message != null)
          Text(
            message,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
      ],
    );
  }
}
