import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/compressed_image.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/product_image.dart';
import 'package:tienda_al_dia/features/multimedia/domain/failures/multimedia_failure.dart';
import 'package:tienda_al_dia/features/multimedia/domain/repositories/image_repository.dart';

class SaveProductImage {
  const SaveProductImage(this._repository);

  final ImageRepository _repository;

  Future<Either<MultimediaFailure, ProductImage>> call(
    CompressedImage image, {
    String? productId,
  }) => _repository.save(image, productId: productId);
}
