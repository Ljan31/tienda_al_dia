import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/barcode_format_kind.dart';

part 'scanned_barcode.freezed.dart';

@freezed
abstract class ScannedBarcode with _$ScannedBarcode {
  const factory ScannedBarcode({
    required String value,
    required BarcodeFormatKind format,
    required DateTime scannedAt,
  }) = _ScannedBarcode;
}
