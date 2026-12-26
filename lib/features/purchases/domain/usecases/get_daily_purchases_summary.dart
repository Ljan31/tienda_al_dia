import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/permission.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/daily_purchases_summary.dart';
import 'package:tienda_al_dia/features/purchases/domain/failures/purchases_failure.dart';
import 'package:tienda_al_dia/features/purchases/domain/repositories/purchases_repository.dart';
import 'package:tienda_al_dia/features/purchases/domain/services/purchases_authorizer.dart';

class GetDailyPurchasesSummary {
  const GetDailyPurchasesSummary(this._purchases, this._authorizer);

  final PurchasesRepository _purchases;
  final PurchasesAuthorizer _authorizer;

  Future<Either<PurchasesFailure, DailyPurchasesSummary>> call(
    DateTime day,
  ) async {
    final auth = await _authorizer.require(Permission.viewReports);
    return switch (auth) {
      Left(value: final failure) => left(failure),
      Right() => _purchases.getDailySummary(day),
    };
  }
}
