enum PaymentMethod {
  cash('cash', 'Efectivo'),
  qr('qr', 'QR');

  const PaymentMethod(this.code, this.label);

  /// Valor guardado en `sales.payment_method`.
  final String code;
  final String label;

  static PaymentMethod fromCode(String code) => values.firstWhere(
    (method) => method.code == code,
    orElse: () => throw FormatException('Método de pago desconocido', code),
  );
}
