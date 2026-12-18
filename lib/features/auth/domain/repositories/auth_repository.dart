import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/auth_user.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/user_credentials.dart';
import 'package:tienda_al_dia/features/auth/domain/failures/auth_failure.dart';

abstract interface class AuthRepository {
  Future<Either<AuthFailure, AuthUser>> getOwner();

  Future<Either<AuthFailure, List<AuthUser>>> getUsers({
    bool onlyActive = false,
  });

  Future<Either<AuthFailure, AuthUser>> getUser(String userId);

  Future<Either<AuthFailure, UserCredentials>> getCredentials(String userId);

  Future<Either<AuthFailure, bool>> isNameTaken(
    String name, {
    String? excludingUserId,
  });

  Future<Either<AuthFailure, AuthUser>> configureOwner({
    required String ownerId,
    required String name,
    required String pinHash,
  });

  Future<Either<AuthFailure, AuthUser>> createCashier({
    required String name,
    required String pinHash,
  });

  Future<Either<AuthFailure, AuthUser>> renameUser({
    required String userId,
    required String name,
  });

  Future<Either<AuthFailure, AuthUser>> updatePinHash({
    required String userId,
    required String pinHash,
  });

  Future<Either<AuthFailure, AuthUser>> setActive({
    required String userId,
    required bool isActive,
  });
}
