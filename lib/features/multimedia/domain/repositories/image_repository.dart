import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/compressed_image.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/image_origin.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/picked_image.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/product_image.dart';
import 'package:tienda_al_dia/features/multimedia/domain/failures/multimedia_failure.dart';

abstract interface class ImageRepository {
  /// `Right(null)` cuando el usuario cancela.
  Future<Either<MultimediaFailure, PickedImage?>> pick(ImageOrigin origin);

  /// No modifica ni elimina el archivo original.
  Future<Either<MultimediaFailure, CompressedImage>> compress(
    PickedImage image,
  );

  /// Escribe un archivo nuevo con nombre único; nunca sobrescribe otro.
  Future<Either<MultimediaFailure, ProductImage>> save(
    CompressedImage image, {
    String? productId,
  });

  /// `Right(null)` si la ruta es válida pero el archivo ya no existe.
  Future<Either<MultimediaFailure, ProductImage?>> get(String relativePath);

  /// `Right(false)` si el archivo ya no existía.
  Future<Either<MultimediaFailure, bool>> delete(String relativePath);
}
