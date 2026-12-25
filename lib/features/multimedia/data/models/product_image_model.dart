import 'package:tienda_al_dia/features/multimedia/domain/entities/product_image.dart';

class ProductImageModel {
  const ProductImageModel({required this.relativePath, required this.sizeBytes});

  final String relativePath;
  final int sizeBytes;

  ProductImage toEntity() =>
      ProductImage(relativePath: relativePath, sizeBytes: sizeBytes);
}
