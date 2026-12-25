import 'package:tienda_al_dia/features/multimedia/domain/entities/barcode_format_kind.dart';

class RawBarcodeDetection {
  const RawBarcodeDetection({required this.value, required this.format});

  final String? value;
  final BarcodeFormatKind format;
}
