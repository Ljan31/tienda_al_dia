import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_draft.freezed.dart';

@freezed
abstract class ProductDraft with _$ProductDraft {
  const factory ProductDraft({
    required String name,
    required String categoryId,
    required String baseUnitId,
    required double salePrice,
    required double minStock,
    String? description,
    String? barcode,
    String? imagePath,
  }) = _ProductDraft;
}
