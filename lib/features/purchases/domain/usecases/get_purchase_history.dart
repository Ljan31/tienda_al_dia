import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/permission.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/purchase.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/purchases_query.dart';
import 'package:tienda_al_dia/features/purchases/domain/failures/purchases_failure.dart';
import 'package:tienda_al_dia/features/purchases/domain/repositories/purchases_repository.dart';
import 'package:tienda_al_dia/features/purchases/domain/services/purchases_authorizer.dart';

class GetPurchaseHistory {
  const GetPurchaseHistory(this._purchases, this._authorizer);

  static const maxPageSize = 100;

  final PurchasesRepository _purchases;
  final PurchasesAuthorizer _authorizer;

  Future<Either<PurchasesFailure, List<Purchase>>> call(
    PurchasesQuery query,
  ) async {
    final auth = await _authorizer.require(Permission.registerPurchases);
    final from = query.from;
    final to = query.to;
    return switch (auth) {
      Left(value: final failure) => left(failure),
      Right()
          when query.limit < 1 ||
              query.limit > maxPageSize ||
              query.offset < 0 ||
              (from != null && to != null && !from.isBefore(to)) =>
        left(const InvalidPurchasesQueryFailure()),
      Right() => _purchases.getHistory(query),
    };
  }
}
