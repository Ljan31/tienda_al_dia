import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/auth_user.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/permission.dart';
import 'package:tienda_al_dia/features/auth/domain/failures/auth_failure.dart';
import 'package:tienda_al_dia/features/auth/domain/repositories/auth_repository.dart';
import 'package:tienda_al_dia/features/auth/domain/services/session_guard.dart';

class ListUsersUseCase {
  const ListUsersUseCase(this._repository, this._guard);

  final AuthRepository _repository;
  final SessionGuard _guard;

  Future<Either<AuthFailure, List<AuthUser>>> call() {
    return _guard.guarded<List<AuthUser>>(
      Permission.manageUsers,
      (_) => _repository.getUsers(),
    );
  }
}
