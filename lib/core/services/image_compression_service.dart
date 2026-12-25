import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';

class ImageCompressionConfig {
  const ImageCompressionConfig({
    this.maxWidth = 1024,
    this.maxHeight = 1024,
    this.quality = 80,
    this.minQuality = 50,
    this.qualityStep = 10,
    this.targetBytes = 300 * 1024,
  }) : assert(quality >= minQuality, 'quality debe ser >= minQuality'),
       assert(qualityStep > 0, 'qualityStep debe ser positivo');

  final int maxWidth;
  final int maxHeight;
  final int quality;
  final int minQuality;
  final int qualityStep;
  final int targetBytes;
}

class ImageEncodeRequest {
  const ImageEncodeRequest({
    required this.sourcePath,
    required this.maxWidth,
    required this.maxHeight,
    required this.quality,
  });

  final String sourcePath;
  final int maxWidth;
  final int maxHeight;
  final int quality;
}

typedef ImageEncoder = Future<Uint8List?> Function(ImageEncodeRequest request);

class CompressionResult {
  const CompressionResult({
    required this.bytes,
    required this.quality,
    required this.withinTarget,
  });

  final Uint8List bytes;
  final int quality;
  final bool withinTarget;
}

class ImageCompressionException implements Exception {
  const ImageCompressionException([this.cause]);

  final Object? cause;

  @override
  String toString() => 'ImageCompressionException($cause)';
}

/// Genera JPEG en memoria. Nunca escribe ni elimina el archivo de origen.
class ImageCompressionService {
  ImageCompressionService({
    this.config = const ImageCompressionConfig(),
    ImageEncoder? encoder,
  }) : _encoder = encoder ?? _flutterImageCompressEncoder;

  final ImageCompressionConfig config;
  final ImageEncoder _encoder;

  /// Baja la calidad por pasos hasta alcanzar el tamaño objetivo o la calidad
  /// mínima. No garantiza el tamaño objetivo.
  Future<CompressionResult> compress(String sourcePath) async {
    var quality = config.quality;

    while (true) {
      final bytes = await _encode(sourcePath, quality);
      final withinTarget = bytes.length <= config.targetBytes;
      if (withinTarget || quality <= config.minQuality) {
        return CompressionResult(
          bytes: bytes,
          quality: quality,
          withinTarget: withinTarget,
        );
      }
      final next = quality - config.qualityStep;
      quality = next < config.minQuality ? config.minQuality : next;
    }
  }

  Future<Uint8List> _encode(String sourcePath, int quality) async {
    final Uint8List? bytes;
    try {
      bytes = await _encoder(
        ImageEncodeRequest(
          sourcePath: sourcePath,
          maxWidth: config.maxWidth,
          maxHeight: config.maxHeight,
          quality: quality,
        ),
      );
    } on Exception catch (error) {
      throw ImageCompressionException(error);
    }
    if (bytes == null || bytes.isEmpty) throw const ImageCompressionException();
    return bytes;
  }

  static Future<Uint8List?> _flutterImageCompressEncoder(
    ImageEncodeRequest request,
  ) => FlutterImageCompress.compressWithFile(
    request.sourcePath,
    minWidth: request.maxWidth,
    minHeight: request.maxHeight,
    quality: request.quality,
  );
}
