import 'dart:async';

import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/barcode_format_kind.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/raw_barcode_detection.dart';
import 'package:tienda_al_dia/features/multimedia/domain/failures/multimedia_failure.dart';

abstract interface class BarcodeScannerSource {
  Stream<RawBarcodeDetection> get detections;

  Stream<MultimediaFailure> get issues;

  Future<void> start();

  Future<void> stop();
}

class MobileScannerSource implements BarcodeScannerSource {
  MobileScannerSource(this.controller) {
    controller.addListener(_onStateChanged);
  }

  static const supportedFormats = [
    BarcodeFormat.ean13,
    BarcodeFormat.ean8,
    BarcodeFormat.upcA,
    BarcodeFormat.upcE,
    BarcodeFormat.code128,
    BarcodeFormat.code39,
    BarcodeFormat.qrCode,
  ];

  final MobileScannerController controller;
  final _issues = StreamController<MultimediaFailure>.broadcast();
  MobileScannerErrorCode? _lastReportedCode;

  @override
  Stream<RawBarcodeDetection> get detections => controller.barcodes.expand(
    (capture) => capture.barcodes.map(
      (barcode) => RawBarcodeDetection(
        value: barcode.rawValue,
        format: _mapFormat(barcode.format),
      ),
    ),
  );

  @override
  Stream<MultimediaFailure> get issues => _issues.stream;

  @override
  Future<void> start() async {
    try {
      await controller.start();
    } on MobileScannerException catch (error) {
      _lastReportedCode = null;
      _report(error);
    }
  }

  @override
  Future<void> stop() async {
    try {
      await controller.stop();
    } on MobileScannerException {
      return;
    }
  }

  Future<void> dispose() async {
    controller.removeListener(_onStateChanged);
    await _issues.close();
  }

  void _onStateChanged() {
    final error = controller.value.error;
    if (error == null) {
      _lastReportedCode = null;
      return;
    }
    _report(error);
  }

  void _report(MobileScannerException error) {
    if (_issues.isClosed || error.errorCode == _lastReportedCode) return;
    _lastReportedCode = error.errorCode;
    _issues.add(mapScannerError(error.errorCode));
  }

  static MultimediaFailure mapScannerError(MobileScannerErrorCode code) =>
      switch (code) {
        MobileScannerErrorCode.permissionDenied =>
          MediaPermissionDeniedFailure(MediaPermission.camera),
        MobileScannerErrorCode.unsupported => const BarcodeScannerFailure(
          'Este dispositivo no admite el escáner de códigos.',
        ),
        _ => const BarcodeScannerFailure(
          'No se pudo usar la cámara. Cierra otras apps que la usen e '
          'intenta de nuevo.',
        ),
      };

  static BarcodeFormatKind _mapFormat(BarcodeFormat format) => switch (format) {
    BarcodeFormat.ean13 => BarcodeFormatKind.ean13,
    BarcodeFormat.ean8 => BarcodeFormatKind.ean8,
    BarcodeFormat.upcA => BarcodeFormatKind.upcA,
    BarcodeFormat.upcE => BarcodeFormatKind.upcE,
    BarcodeFormat.code128 => BarcodeFormatKind.code128,
    BarcodeFormat.code39 => BarcodeFormatKind.code39,
    BarcodeFormat.qrCode => BarcodeFormatKind.qr,
    _ => BarcodeFormatKind.unknown,
  };
}
