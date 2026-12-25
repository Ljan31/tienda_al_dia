import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/product_image.dart';
import 'package:tienda_al_dia/features/multimedia/domain/failures/multimedia_failure.dart';
import 'package:tienda_al_dia/features/multimedia/domain/repositories/image_repository.dart';

class GetProductImage {
  const GetProductImage(this._repository);

  final ImageRepository _repository;

  Future<Either<MultimediaFailure, ProductImage?>> call(String? relativePath) {
    final path = relativePath?.trim();
    if (path == null || path.isEmpty) return Future.value(right(null));
    return _repository.get(path);
  }
}
