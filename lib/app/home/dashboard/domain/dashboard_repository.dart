import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/core/errors/failure.dart';
import 'package:tienda_al_dia/app/home/dashboard/domain/dashboard_entities.dart';

sealed class DashboardFailure extends Failure {
  const DashboardFailure(super.message);
}

final class DashboardUnauthorizedFailure extends DashboardFailure {
  const DashboardUnauthorizedFailure()
    : super('Solo el propietario puede ver los reportes.');
}

final class DashboardStorageFailure extends DashboardFailure {
  const DashboardStorageFailure()
    : super('No se pudieron leer los datos locales.');
}

abstract interface class DashboardRepository {
  /// Lectura consistente de todos los indicadores; no escribe nada.
  Future<Either<DashboardFailure, DashboardReport>> getReport(
    DateRange range,
    TopSort sort,
  );

  /// Emite después de confirmarse cada escritura que afecta al reporte.
  Stream<void> watchChanges();
}
