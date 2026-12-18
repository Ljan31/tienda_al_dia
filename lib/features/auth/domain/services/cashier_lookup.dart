import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/auth_user.dart';
import 'package:tienda_al_dia/features/auth/domain/failures/auth_failure.dart';
import 'package:tienda_al_dia/features/auth/domain/repositories/auth_repository.dart';
import 'package:tienda_al_dia/features/auth/domain/utils/either_extensions.dart';

class CashierLookup {
  const CashierLookup(this._repository);

  final AuthRepository _repository;

  Future<Either<AuthFailure, AuthUser>> find(String userId) async {
    final result = await _repository.getUser(userId);
    final user = result.valueOrNull;
    if (user == null) return result;
    if (user.isOwner) return left(const CannotModifyOwnerFailure());
    return right(user);
  }
}
