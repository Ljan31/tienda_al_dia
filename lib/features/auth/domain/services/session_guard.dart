import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/auth_user.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/permission.dart';
import 'package:tienda_al_dia/features/auth/domain/failures/auth_failure.dart';
import 'package:tienda_al_dia/features/auth/domain/repositories/session_repository.dart';
import 'package:tienda_al_dia/features/auth/domain/utils/either_extensions.dart';

class SessionGuard {
  const SessionGuard(this._session);

  final SessionRepository _session;

  Either<AuthFailure, AuthUser> require(Permission permission) {
    final user = _session.current;
    if (user == null) return left(const NotAuthenticatedFailure());
    if (!user.isActive || !user.can(permission)) {
      return left(const PermissionDeniedFailure());
    }
    return right(user);
  }

  Future<Either<AuthFailure, T>> guarded<T>(
    Permission permission,
    Future<Either<AuthFailure, T>> Function(AuthUser actor) action,
  ) async {
    final result = require(permission);
    final failure = result.failureOrNull;
    if (failure != null) return left(failure);
    return action(result.valueOrNull!);
  }
}
