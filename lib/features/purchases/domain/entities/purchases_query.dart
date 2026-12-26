import 'package:freezed_annotation/freezed_annotation.dart';

part 'purchases_query.freezed.dart';

@freezed
abstract class PurchasesQuery with _$PurchasesQuery {
  /// [from] es inclusivo y [to] exclusivo, en hora local.
  const factory PurchasesQuery({
    DateTime? from,
    DateTime? to,
    String? supplier,
    @Default(20) int limit,
    @Default(0) int offset,
  }) = _PurchasesQuery;
}
