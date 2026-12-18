import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/auth_user.dart';
import 'package:tienda_al_dia/features/auth/domain/failures/auth_failure.dart';
import 'package:tienda_al_dia/features/auth/domain/repositories/auth_repository.dart';

class GetLoginUsersUseCase {
  const GetLoginUsersUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<AuthFailure, List<AuthUser>>> call() =>
      _repository.getUsers(onlyActive: true);
}
