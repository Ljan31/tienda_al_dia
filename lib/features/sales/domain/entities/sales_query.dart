import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/payment_method.dart';

part 'sales_query.freezed.dart';

@freezed
abstract class SalesQuery with _$SalesQuery {
  /// [from] es inclusivo y [to] exclusivo, en hora local.
  const factory SalesQuery({
    DateTime? from,
    DateTime? to,
    PaymentMethod? paymentMethod,
    String? userId,
    @Default(20) int limit,
    @Default(0) int offset,
  }) = _SalesQuery;
}
