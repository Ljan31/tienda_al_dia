import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/barcode_format_kind.dart';
import 'package:tienda_al_dia/features/multimedia/domain/failures/multimedia_failure.dart';

class BarcodeValidator {
  const BarcodeValidator();

  static const maxGenericLength = 48;
  static const maxCode128Length = 80;
  static const maxQrLength = 200;

  static final _digits = RegExp(r'^\d+$');
  static final _code39 = RegExp(r'^[0-9A-Z\-. $/+%]+$');
  static final _generic = RegExp(r'^[\x21-\x7E]+$');
  static final _printable = RegExp(r'^[\x20-\x7E]+$');

  /// Devuelve el código normalizado (sin espacios en los extremos).
  /// Con [format] desconocido (ingreso manual) se infiere por longitud.
  Either<MultimediaFailure, String> validate(
    String? raw, {
    BarcodeFormatKind format = BarcodeFormatKind.unknown,
  }) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) {
      return left(const InvalidBarcodeFailure('El código está vacío.'));
    }

    final error = switch (format) {
      BarcodeFormatKind.ean13 => _gs1(value, 13, 'EAN-13'),
      BarcodeFormatKind.ean8 => _gs1(value, 8, 'EAN-8'),
      BarcodeFormatKind.upcA => _gs1(value, 12, 'UPC-A'),
      BarcodeFormatKind.upcE => _upcE(value),
      BarcodeFormatKind.code128 => _code128(value),
      BarcodeFormatKind.code39 => _code39Rule(value),
      BarcodeFormatKind.qr => _qr(value),
      BarcodeFormatKind.unknown => _inferred(value),
    };
    return error == null ? right(value) : left(InvalidBarcodeFailure(error));
  }

  String? _inferred(String value) {
    if (_digits.hasMatch(value)) {
      switch (value.length) {
        case 13:
          return _gs1(value, 13, 'EAN-13');
        case 12:
          return _gs1(value, 12, 'UPC-A');
        case 8:
          final asEan8 = _gs1(value, 8, 'EAN-8');
          return asEan8 == null || _upcE(value) == null
              ? null
              : 'El dígito verificador del código no es válido.';
      }
    }
    if (value.length > maxGenericLength) {
      return 'El código admite hasta $maxGenericLength caracteres.';
    }
    if (!_generic.hasMatch(value)) {
      return 'El código solo admite letras, números y símbolos sin espacios.';
    }
    return null;
  }

  String? _gs1(String value, int length, String name) {
    if (!_digits.hasMatch(value) || value.length != length) {
      return '$name debe tener $length dígitos.';
    }
    return _checkDigitValid(value)
        ? null
        : 'El dígito verificador de $name no es válido.';
  }

  String? _upcE(String value) {
    if (!_digits.hasMatch(value) || value.length != 8) {
      return 'UPC-E debe tener 8 dígitos.';
    }
    final expanded = _expandUpcE(value);
    return expanded != null && _checkDigitValid(expanded)
        ? null
        : 'El dígito verificador de UPC-E no es válido.';
  }

  String? _code128(String value) {
    if (value.length > maxCode128Length) {
      return 'Code 128 admite hasta $maxCode128Length caracteres.';
    }
    return _printable.hasMatch(value)
        ? null
        : 'Code 128 contiene caracteres no permitidos.';
  }

  String? _code39Rule(String value) {
    if (value.length > maxGenericLength) {
      return 'Code 39 admite hasta $maxGenericLength caracteres.';
    }
    return _code39.hasMatch(value)
        ? null
        : 'Code 39 solo admite 0-9, A-Z y - . \$ / + % espacio.';
  }

  String? _qr(String value) =>
      value.length > maxQrLength
      ? 'El QR admite hasta $maxQrLength caracteres.'
      : null;

  static bool _checkDigitValid(String digits) {
    final body = digits.substring(0, digits.length - 1);
    var sum = 0;
    for (var i = 0; i < body.length; i++) {
      final fromRight = body.length - 1 - i;
      sum += int.parse(body[i]) * (fromRight.isEven ? 3 : 1);
    }
    return (10 - sum % 10) % 10 == int.parse(digits[digits.length - 1]);
  }

  static String? _expandUpcE(String value) {
    final system = value[0];
    if (system != '0' && system != '1') return null;
    final d = value.substring(1, 7);
    final check = value[7];
    final body = switch (d[5]) {
      '0' || '1' || '2' => '${d[0]}${d[1]}${d[5]}0000${d[2]}${d[3]}${d[4]}',
      '3' => '${d[0]}${d[1]}${d[2]}00000${d[3]}${d[4]}',
      '4' => '${d[0]}${d[1]}${d[2]}${d[3]}00000${d[4]}',
      _ => '${d[0]}${d[1]}${d[2]}${d[3]}${d[4]}0000${d[5]}',
    };
    return '$system$body$check';
  }
}
