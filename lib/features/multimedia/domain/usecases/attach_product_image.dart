import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/multimedia/domain/either_chain.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/image_origin.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/product_image.dart';
import 'package:tienda_al_dia/features/multimedia/domain/failures/multimedia_failure.dart';
import 'package:tienda_al_dia/features/multimedia/domain/repositories/image_repository.dart';
import 'package:tienda_al_dia/features/multimedia/domain/usecases/capture_product_image.dart';
import 'package:tienda_al_dia/features/multimedia/domain/usecases/compress_product_image.dart';
import 'package:tienda_al_dia/features/multimedia/domain/usecases/pick_product_image.dart';
import 'package:tienda_al_dia/features/multimedia/domain/usecases/save_product_image.dart';

/// Flujo completo: seleccionar o capturar, validar, comprimir y guardar.
/// El archivo anterior del producto no se toca: eso lo decide Products.
class AttachProductImage {
  const AttachProductImage(
    this._pick,
    this._capture,
    this._compress,
    this._save,
  );

  final PickProductImage _pick;
  final CaptureProductImage _capture;
  final CompressProductImage _compress;
  final SaveProductImage _save;

  /// `Right(null)` cuando el usuario cancela.
  Future<Either<MultimediaFailure, ProductImage?>> call(
    ImageOrigin origin, {
    String? productId,
  }) async {
    final picked = await switch (origin) {
      ImageOrigin.camera => _capture(),
      ImageOrigin.gallery => _pick(),
    };

    return picked.andThenAsync((image) async {
      if (image == null) return right<MultimediaFailure, ProductImage?>(null);
      final saved = await _compress(image).andThen(
        (compressed) => _save(compressed, productId: productId),
      );
      return saved.map<ProductImage?>((value) => value);
    });
  }
}
