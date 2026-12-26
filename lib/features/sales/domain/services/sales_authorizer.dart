import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/permission.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/auth_user.dart';
import 'package:tienda_al_dia/features/auth/domain/repositories/auth_repository.dart';
import 'package:tienda_al_dia/features/auth/domain/services/session_guard.dart';
import 'package:tienda_al_dia/features/sales/domain/failures/sales_failure.dart';

/// Reutiliza las reglas de Auth y confirma que el usuario siga activo en la
/// base, no solo en la sesión en memoria.
class SalesAuthorizer {
  const SalesAuthorizer(this._guard, this._users);

  final SessionGuard _guard;
  final AuthRepository _users;

  Future<Either<SalesFailure, AuthUser>> require(Permission permission) async {
    final session = _guard.require(permission).toNullable();
    if (session == null) return left(const SaleUnauthorizedFailure());

    final stored = await _users.getUser(session.id);
    return stored.fold(
      (_) => left(const SaleUnauthorizedFailure()),
      (user) => user.isActive && user.can(permission)
          ? right(user)
          : left(const SaleUnauthorizedFailure()),
    );
  }
}
