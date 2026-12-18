import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/auth_user.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/permission.dart';
import 'package:tienda_al_dia/features/auth/domain/failures/auth_failure.dart';
import 'package:tienda_al_dia/features/auth/domain/repositories/auth_repository.dart';
import 'package:tienda_al_dia/features/auth/domain/services/credential_validator.dart';
import 'package:tienda_al_dia/features/auth/domain/services/pin_hasher.dart';
import 'package:tienda_al_dia/features/auth/domain/services/session_guard.dart';
import 'package:tienda_al_dia/features/auth/domain/utils/either_extensions.dart';

class CreateCashierUseCase {
  const CreateCashierUseCase({
    required AuthRepository repository,
    required SessionGuard guard,
    required PinHasher hasher,
  })  : _repository = repository,
        _guard = guard,
        _hasher = hasher;

  final AuthRepository _repository;
  final SessionGuard _guard;
  final PinHasher _hasher;

  Future<Either<AuthFailure, AuthUser>> call({
    required String name,
    required String pin,
    required String pinConfirmation,
  }) {
    return _guard.guarded<AuthUser>(Permission.manageUsers, (_) async {
      final cleanName = name.trim();
      final invalid = CredentialValidator.name(cleanName) ??
          CredentialValidator.pin(pin, pinConfirmation);
      if (invalid != null) return left(invalid);

      final taken = await _repository.isNameTaken(cleanName);
      final failure = taken.failureOrNull;
      if (failure != null) return left(failure);
      if (taken.valueOrNull ?? false) {
        return left(const DuplicateUserNameFailure());
      }

      final pinHash = await _hasher.hash(pin);
      return _repository.createCashier(name: cleanName, pinHash: pinHash);
    });
  }
}
