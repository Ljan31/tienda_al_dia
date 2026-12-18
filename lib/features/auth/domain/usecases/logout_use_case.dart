import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/failures/auth_failure.dart';
import 'package:tienda_al_dia/features/auth/domain/repositories/session_repository.dart';

class LogoutUseCase {
  const LogoutUseCase(this._session);

  final SessionRepository _session;

  Either<AuthFailure, Unit> call() {
    _session.clear();
    return right(unit);
  }
}
