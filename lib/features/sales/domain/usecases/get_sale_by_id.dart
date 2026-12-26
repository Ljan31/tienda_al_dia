import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/permission.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/sale.dart';
import 'package:tienda_al_dia/features/sales/domain/failures/sales_failure.dart';
import 'package:tienda_al_dia/features/sales/domain/repositories/sales_repository.dart';
import 'package:tienda_al_dia/features/sales/domain/services/sales_authorizer.dart';

class GetSaleById {
  const GetSaleById(this._sales, this._authorizer);

  final SalesRepository _sales;
  final SalesAuthorizer _authorizer;

  Future<Either<SalesFailure, Sale>> call(String id) async {
    final auth = await _authorizer.require(Permission.viewOwnSales);
    switch (auth) {
      case Left(value: final failure):
        return left(failure);
      case Right(value: final user):
        final found = await _sales.getById(id);
        return found.flatMap(
          (sale) => user.can(Permission.viewAllSales) || sale.userId == user.id
              ? right(sale)
              : left(const SaleUnauthorizedFailure()),
        );
    }
  }
}
