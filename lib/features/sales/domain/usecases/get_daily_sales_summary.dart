import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/permission.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/daily_sales_summary.dart';
import 'package:tienda_al_dia/features/sales/domain/failures/sales_failure.dart';
import 'package:tienda_al_dia/features/sales/domain/repositories/sales_repository.dart';
import 'package:tienda_al_dia/features/sales/domain/services/sales_authorizer.dart';

class GetDailySalesSummary {
  const GetDailySalesSummary(this._sales, this._authorizer);

  final SalesRepository _sales;
  final SalesAuthorizer _authorizer;

  /// Incluye la ganancia, por eso exige permiso de reportes.
  Future<Either<SalesFailure, DailySalesSummary>> call(DateTime day) async {
    final auth = await _authorizer.require(Permission.viewReports);
    return switch (auth) {
      Left(value: final failure) => left(failure),
      Right() => _sales.getDailySummary(day),
    };
  }
}
