import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/auth_user.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/permission.dart';
import 'package:tienda_al_dia/features/auth/domain/failures/auth_failure.dart';
import 'package:tienda_al_dia/features/auth/domain/repositories/auth_repository.dart';
import 'package:tienda_al_dia/features/auth/domain/services/cashier_lookup.dart';
import 'package:tienda_al_dia/features/auth/domain/services/credential_validator.dart';
import 'package:tienda_al_dia/features/auth/domain/services/session_guard.dart';
import 'package:tienda_al_dia/features/auth/domain/utils/either_extensions.dart';

class RenameCashierUseCase {
  RenameCashierUseCase({
    required AuthRepository repository,
    required SessionGuard guard,
  })  : _repository = repository,
        _guard = guard,
        _lookup = CashierLookup(repository);

  final AuthRepository _repository;
  final SessionGuard _guard;
  final CashierLookup _lookup;

  Future<Either<AuthFailure, AuthUser>> call({
    required String userId,
    required String name,
  }) {
    return _guard.guarded<AuthUser>(Permission.manageUsers, (_) async {
      final cleanName = name.trim();
      final invalid = CredentialValidator.name(cleanName);
      if (invalid != null) return left(invalid);

      final target = await _lookup.find(userId);
      final lookupFailure = target.failureOrNull;
      if (lookupFailure != null) return left(lookupFailure);

      final taken = await _repository.isNameTaken(
        cleanName,
        excludingUserId: userId,
      );
      final failure = taken.failureOrNull;
      if (failure != null) return left(failure);
      if (taken.valueOrNull ?? false) {
        return left(const DuplicateUserNameFailure());
      }

      return _repository.renameUser(userId: userId, name: cleanName);
    });
  }
}
