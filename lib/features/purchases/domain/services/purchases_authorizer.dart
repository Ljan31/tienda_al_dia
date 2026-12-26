import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/permission.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/auth_user.dart';
import 'package:tienda_al_dia/features/auth/domain/repositories/auth_repository.dart';
import 'package:tienda_al_dia/features/auth/domain/services/session_guard.dart';
import 'package:tienda_al_dia/features/purchases/domain/failures/purchases_failure.dart';

class PurchasesAuthorizer {
  const PurchasesAuthorizer(this._guard, this._users);

  final SessionGuard _guard;
  final AuthRepository _users;

  Future<Either<PurchasesFailure, AuthUser>> require(
    Permission permission,
  ) async {
    final session = _guard.require(permission).toNullable();
    if (session == null) return left(const PurchaseUnauthorizedFailure());

    final stored = await _users.getUser(session.id);
    return stored.fold(
      (_) => left(const PurchaseUnauthorizedFailure()),
      (user) => user.isActive && user.can(permission)
          ? right(user)
          : left(const PurchaseUnauthorizedFailure()),
    );
  }
}
