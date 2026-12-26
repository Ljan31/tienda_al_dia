import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/permission.dart';
import 'package:tienda_al_dia/features/auth/domain/repositories/auth_repository.dart';
import 'package:tienda_al_dia/features/auth/domain/services/session_guard.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/purchases_query.dart';
import 'package:tienda_al_dia/features/purchases/domain/usecases/get_purchase_history.dart';
import 'package:tienda_al_dia/app/home/dashboard/domain/dashboard_entities.dart';
import 'package:tienda_al_dia/app/home/dashboard/domain/dashboard_repository.dart';

class GetDashboardReport {
  const GetDashboardReport(
    this._repository,
    this._guard,
    this._users,
    this._purchaseHistory,
  );

  final DashboardRepository _repository;
  final SessionGuard _guard;
  final AuthRepository _users;
  final GetPurchaseHistory _purchaseHistory;

  Future<Either<DashboardFailure, DashboardReport>> call(
    DateRange range,
    TopSort sort,
  ) async {
    final session = _guard.require(Permission.viewReports).toNullable();
    if (session == null) return left(const DashboardUnauthorizedFailure());

    final stored = (await _users.getUser(session.id)).toNullable();
    if (stored == null ||
        !stored.isActive ||
        !stored.can(Permission.viewReports)) {
      return left(const DashboardUnauthorizedFailure());
    }

    final report = await _repository.getReport(range, sort);
    switch (report) {
      case Left(value: final failure):
        return left(failure);
      case Right(value: final data):
        final latest = await _purchaseHistory(
          PurchasesQuery(from: range.from, to: range.to, limit: 3),
        );
        return latest
            .mapLeft<DashboardFailure>((_) => const DashboardStorageFailure())
            .map((items) => data.copyWith(latestPurchases: items));
    }
  }
}
