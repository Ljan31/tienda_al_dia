import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/raw_barcode_detection.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/scanned_barcode.dart';
import 'package:tienda_al_dia/features/multimedia/domain/failures/multimedia_failure.dart';
import 'package:tienda_al_dia/features/multimedia/domain/services/barcode_validator.dart';

class BarcodeScanSession {
  BarcodeScanSession({
    BarcodeValidator validator = const BarcodeValidator(),
    DateTime Function()? clock,
  }) : _validator = validator,
       _now = clock ?? DateTime.now;

  final BarcodeValidator _validator;
  final DateTime Function() _now;
  String? _lastSignature;

  /// Devuelve `null` cuando la lectura repite la anterior consecutiva.
  Either<MultimediaFailure, ScannedBarcode>? process(RawBarcodeDetection raw) {
    final signature = '${raw.format.name}|${raw.value ?? ''}';
    if (signature == _lastSignature) return null;
    _lastSignature = signature;

    return _validator
        .validate(raw.value, format: raw.format)
        .map(
          (value) => ScannedBarcode(
            value: value,
            format: raw.format,
            scannedAt: _now(),
          ),
        );
  }

  void reset() => _lastSignature = null;
}
