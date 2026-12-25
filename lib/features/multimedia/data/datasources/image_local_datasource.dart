import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/image_origin.dart';

class ImagePickerException implements Exception {
  const ImagePickerException(this.code);

  final String code;

  @override
  String toString() => 'ImagePickerException($code)';
}

abstract interface class ImagePickerSource {
  /// Ruta del archivo elegido, o `null` si el usuario cancela.
  Future<String?> pick(ImageOrigin origin);
}

class ImagePickerLocalSource implements ImagePickerSource {
  ImagePickerLocalSource([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<String?> pick(ImageOrigin origin) async {
    try {
      final file = await _picker.pickImage(
        source: switch (origin) {
          ImageOrigin.camera => ImageSource.camera,
          ImageOrigin.gallery => ImageSource.gallery,
        },
      );
      return file?.path;
    } on PlatformException catch (error) {
      throw ImagePickerException(error.code);
    }
  }
}
