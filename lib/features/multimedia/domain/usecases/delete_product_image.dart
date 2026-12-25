import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/multimedia/domain/failures/multimedia_failure.dart';
import 'package:tienda_al_dia/features/multimedia/domain/repositories/image_repository.dart';

/// Elimina un archivo. Quien lo invoca debe haber confirmado antes que
/// `products.imagePath` ya no apunta a él (p. ej. tras guardar el producto).
class DeleteProductImage {
  const DeleteProductImage(this._repository);

  final ImageRepository _repository;

  Future<Either<MultimediaFailure, bool>> call(String? relativePath) {
    final path = relativePath?.trim();
    if (path == null || path.isEmpty) return Future.value(right(false));
    return _repository.delete(path);
  }
}
