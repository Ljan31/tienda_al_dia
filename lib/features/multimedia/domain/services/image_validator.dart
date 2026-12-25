import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/picked_image.dart';
import 'package:tienda_al_dia/features/multimedia/domain/failures/multimedia_failure.dart';

class ImageValidator {
  const ImageValidator({this.maxBytes = defaultMaxBytes});

  static const defaultMaxBytes = 15 * 1024 * 1024;
  static const allowedExtensions = {'jpg', 'jpeg', 'png', 'webp'};

  final int maxBytes;

  Either<MultimediaFailure, PickedImage> validate(PickedImage image) {
    final dot = image.path.lastIndexOf('.');
    final extension = dot < 0
        ? ''
        : image.path.substring(dot + 1).toLowerCase();

    if (!allowedExtensions.contains(extension)) {
      return left(
        const InvalidImageFailure('Formato no compatible. Usa JPG, PNG o WebP.'),
      );
    }
    if (image.sizeBytes <= 0) {
      return left(const InvalidImageFailure('El archivo de imagen está vacío.'));
    }
    if (image.sizeBytes > maxBytes) {
      final mb = (maxBytes / (1024 * 1024)).floor();
      return left(InvalidImageFailure('La imagen supera el máximo de $mb MB.'));
    }
    return right(image);
  }
}
