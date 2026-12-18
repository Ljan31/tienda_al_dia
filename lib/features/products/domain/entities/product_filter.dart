import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_filter.freezed.dart';

@freezed
abstract class ProductFilter with _$ProductFilter {
  const factory ProductFilter({
    @Default('') String query,
    String? categoryId,
  }) = _ProductFilter;
}
