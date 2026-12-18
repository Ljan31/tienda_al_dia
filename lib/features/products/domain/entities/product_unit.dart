import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_unit.freezed.dart';

@freezed
abstract class ProductUnit with _$ProductUnit {
  const factory ProductUnit({
    required String id,
    required String name,
    required String abbreviation,
    required bool allowDecimals,
  }) = _ProductUnit;
}
