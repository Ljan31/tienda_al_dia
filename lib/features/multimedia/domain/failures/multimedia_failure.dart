enum MediaPermission { camera, photos }

sealed class MultimediaFailure implements Exception {
  const MultimediaFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

final class InvalidBarcodeFailure extends MultimediaFailure {
  const InvalidBarcodeFailure(super.message);
}

final class DuplicateBarcodeFailure extends MultimediaFailure {
  const DuplicateBarcodeFailure(this.productId)
    : super('Ese código de barras ya está registrado en otro producto.');

  final String productId;
}

final class BarcodeLookupFailure extends MultimediaFailure {
  const BarcodeLookupFailure()
    : super('No se pudo verificar si el código ya existe. Intenta de nuevo.');
}

final class BarcodeScannerFailure extends MultimediaFailure {
  const BarcodeScannerFailure(super.message);
}

final class MediaPermissionDeniedFailure extends MultimediaFailure {
  MediaPermissionDeniedFailure(this.permission)
    : super(
        permission == MediaPermission.camera
            ? 'Sin permiso de cámara. Actívalo en Ajustes > Aplicaciones > '
                  'TiendaAlDía > Permisos.'
            : 'Sin permiso para acceder a las fotografías. Actívalo en '
                  'Ajustes > Aplicaciones > TiendaAlDía > Permisos.',
      );

  final MediaPermission permission;
}

final class ImagePickFailure extends MultimediaFailure {
  const ImagePickFailure(super.message);
}

final class InvalidImageFailure extends MultimediaFailure {
  const InvalidImageFailure(super.message);
}

final class ImageNotFoundFailure extends MultimediaFailure {
  const ImageNotFoundFailure() : super('No se encontró el archivo de imagen.');
}

final class UnsafeImagePathFailure extends MultimediaFailure {
  const UnsafeImagePathFailure() : super('La ruta de la imagen no es válida.');
}

final class ImageCompressionFailure extends MultimediaFailure {
  const ImageCompressionFailure()
    : super('No se pudo procesar la imagen. Prueba con otra fotografía.');
}

final class ImageStorageFailure extends MultimediaFailure {
  const ImageStorageFailure()
    : super('No se pudo guardar la imagen en el dispositivo.');
}
