import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/permission.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/purchase.dart';
import 'package:tienda_al_dia/features/purchases/domain/failures/purchases_failure.dart';
import 'package:tienda_al_dia/features/purchases/domain/repositories/purchases_repository.dart';
import 'package:tienda_al_dia/features/purchases/domain/services/purchases_authorizer.dart';

class GetPurchaseById {
  const GetPurchaseById(this._purchases, this._authorizer);

  final PurchasesRepository _purchases;
  final PurchasesAuthorizer _authorizer;

  Future<Either<PurchasesFailure, Purchase>> call(String id) async {
    final auth = await _authorizer.require(Permission.registerPurchases);
    return switch (auth) {
      Left(value: final failure) => left(failure),
      Right() => _purchases.getById(id),
    };
  }
}
