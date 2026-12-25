import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_image.freezed.dart';

@freezed
abstract class ProductImage with _$ProductImage {
  /// [relativePath] es relativa al directorio de documentos, por ejemplo
  /// `products/<uuid>_<timestamp>.jpg`. Es el valor para `products.imagePath`.
  const factory ProductImage({
    required String relativePath,
    required int sizeBytes,
  }) = _ProductImage;
}
