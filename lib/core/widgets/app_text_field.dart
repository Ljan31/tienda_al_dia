import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Campo de texto estándar, con variante numérica en [AppTextField.numeric].
class AppTextField extends StatelessWidget {
  /// Crea un campo de texto libre.
  const new({
    required this.label,
    this.hint,
    this.controller,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.focusNode,
    this.prefixText,
    this.suffixIcon,
    this.onSuffixPressed,
    this.suffixTooltip,
    this.keyboardType = TextInputType.text,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.enabled = true,
    this.obscureText = false,
    this.maxLength,
    super.key,
  }) : allowDecimals = null,
       assert(
         suffixIcon != null || onSuffixPressed == null,
         'onSuffixPressed requiere un suffixIcon',
       );

  /// Crea un campo numérico no negativo, entero o decimal.
  ///
  /// Con [allowDecimals] acepta punto o coma y normaliza siempre a punto,
  /// de modo que el valor se puede leer con `double.tryParse`.
  const new numeric({
    required this.label,
    bool this.allowDecimals = false,
    this.hint,
    this.controller,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.focusNode,
    this.prefixText,
    this.suffixIcon,
    this.onSuffixPressed,
    this.suffixTooltip,
    this.textInputAction,
    this.enabled = true,
    this.maxLength,
    super.key,
  }) : keyboardType = allowDecimals
           ? const TextInputType.numberWithOptions(decimal: true)
           : TextInputType.number,
       textCapitalization = TextCapitalization.none,
       obscureText = false,
       assert(
         suffixIcon != null || onSuffixPressed == null,
         'onSuffixPressed requiere un suffixIcon',
       );

  /// Etiqueta del campo.
  final String label;

  /// Texto de ayuda cuando el campo está vacío.
  final String? hint;

  /// Controlador del texto.
  final TextEditingController? controller;

  /// Validador para usar dentro de un [Form].
  final FormFieldValidator<String>? validator;

  /// Se invoca con cada cambio de texto.
  final ValueChanged<String>? onChanged;

  /// Se invoca al confirmar desde el teclado.
  final ValueChanged<String>? onFieldSubmitted;

  /// Nodo de foco externo.
  final FocusNode? focusNode;

  /// Prefijo fijo, por ejemplo `Bs. `.
  final String? prefixText;

  /// Ícono al final del campo, por ejemplo el escáner.
  final IconData? suffixIcon;

  /// Acción del [suffixIcon]. Si es `null`, el ícono es decorativo.
  final VoidCallback? onSuffixPressed;

  /// Descripción accesible del botón de sufijo.
  final String? suffixTooltip;

  /// Tipo de teclado.
  final TextInputType keyboardType;

  /// Acción del botón principal del teclado.
  final TextInputAction? textInputAction;

  /// Capitalización automática.
  final TextCapitalization textCapitalization;

  /// `null` en campos de texto; en numéricos indica si admite decimales.
  final bool? allowDecimals;

  /// Si el campo admite interacción.
  final bool enabled;

  /// Oculta el contenido (PIN, contraseñas).
  final bool obscureText;

  /// Longitud máxima del texto.
  final int? maxLength;

  List<TextInputFormatter>? get _inputFormatters => switch (allowDecimals) {
    null => null,
    false => [FilteringTextInputFormatter.digitsOnly],
    true => const [_DecimalInputFormatter()],
  };

  Widget? get _suffix {
    final icon = suffixIcon;
    if (icon == null) return null;
    if (onSuffixPressed == null) return Icon(icon);
    return IconButton(
      icon: Icon(icon),
      tooltip: suffixTooltip,
      onPressed: enabled ? onSuffixPressed : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final prefix = prefixText;

    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      validator: validator,
      onChanged: onChanged,
      onFieldSubmitted: onFieldSubmitted,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      inputFormatters: _inputFormatters,
      enabled: enabled,
      obscureText: obscureText,
      maxLength: maxLength,
      autovalidateMode: AutovalidateMode.onUserInteractionIfError,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        // prefixText se oculta sin foco; prefixIcon queda siempre visible.
        prefixIcon: prefix == null
            ? null
            : Center(
                widthFactor: 1.2,
                child: Text(
                  prefix,
                  style: Theme.of(context).inputDecorationTheme.prefixStyle,
                ),
              ),
        suffixIcon: _suffix,
      ),
    );
  }
}

class _DecimalInputFormatter extends TextInputFormatter {
  const new();

  static final _valid = RegExp(r'^\d*\.?\d*$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(',', '.');
    return _valid.hasMatch(text) ? newValue.copyWith(text: text) : oldValue;
  }
}
