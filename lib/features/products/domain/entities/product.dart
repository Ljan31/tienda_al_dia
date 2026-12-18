import 'package:freezed_annotation/freezed_annotation.dart';

part 'product.freezed.dart';

@freezed
abstract class Product with _$Product {
  const factory Product({
    required String id,
    required String name,
    required String categoryId,
    required String categoryName,
    required String categoryIconName,
    required String baseUnitId,
    required String baseUnitAbbreviation,
    required bool allowDecimals,
    required double purchasePrice,
    required double salePrice,
    required double stock,
    required double minStock,
    required bool isActive,
    String? description,
    String? barcode,
    String? imagePath,
  }) = _Product;
}
