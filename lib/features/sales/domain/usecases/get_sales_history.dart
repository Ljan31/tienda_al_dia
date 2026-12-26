import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/permission.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/sale.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/sales_query.dart';
import 'package:tienda_al_dia/features/sales/domain/failures/sales_failure.dart';
import 'package:tienda_al_dia/features/sales/domain/repositories/sales_repository.dart';
import 'package:tienda_al_dia/features/sales/domain/services/sales_authorizer.dart';

class GetSalesHistory {
  const GetSalesHistory(this._sales, this._authorizer);

  static const maxPageSize = 100;

  final SalesRepository _sales;
  final SalesAuthorizer _authorizer;

  Future<Either<SalesFailure, List<Sale>>> call(SalesQuery query) async {
    final auth = await _authorizer.require(Permission.viewOwnSales);
    switch (auth) {
      case Left(value: final failure):
        return left(failure);
      case Right(value: final user):
        final from = query.from;
        final to = query.to;
        if (query.limit < 1 ||
            query.limit > maxPageSize ||
            query.offset < 0 ||
            (from != null && to != null && !from.isBefore(to))) {
          return left(const InvalidSalesQueryFailure());
        }
        if (user.can(Permission.viewAllSales)) return _sales.getHistory(query);
        if (query.userId != null && query.userId != user.id) {
          return left(const SaleUnauthorizedFailure());
        }
        return _sales.getHistory(query.copyWith(userId: user.id));
    }
  }
}
