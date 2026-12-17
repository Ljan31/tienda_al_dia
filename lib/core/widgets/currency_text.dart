import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda_al_dia/core/theme/app_typography.dart';

/// Muestra un monto en Bolivianos con cifras tabulares.
class CurrencyText extends StatelessWidget {
  /// Crea un [CurrencyText].
  const new(this.amount, {this.style, this.textAlign, super.key});

  /// Monto en Bolivianos.
  final double amount;

  /// Estilo opcional; siempre se le añaden cifras tabulares.
  final TextStyle? style;

  /// Alineación opcional del texto.
  final TextAlign? textAlign;

  static final _formatter = NumberFormat.currency(
    locale: 'en_US',
    symbol: 'Bs. ',
    decimalDigits: 2,
  );

  /// Formatea [amount] como `Bs. 1,250.50`, sin producir `-Bs. 0.00`.
  static String format(double amount) {
    final text = _formatter.format(amount);
    return text == _formatter.format(-0.0) ? _formatter.format(0) : text;
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      format(amount),
      textAlign: textAlign,
      style: AppTypography.numeric(
        style ?? Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}
