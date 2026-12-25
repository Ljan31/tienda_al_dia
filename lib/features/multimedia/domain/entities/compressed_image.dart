import 'dart:typed_data';

class CompressedImage {
  const CompressedImage({required this.bytes, required this.quality});

  final Uint8List bytes;
  final int quality;

  int get sizeBytes => bytes.length;
}
