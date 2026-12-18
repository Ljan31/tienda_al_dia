import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/auth_user.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/permission.dart';
import 'package:tienda_al_dia/features/auth/domain/failures/auth_failure.dart';
import 'package:tienda_al_dia/features/auth/domain/repositories/auth_repository.dart';
import 'package:tienda_al_dia/features/auth/domain/repositories/login_attempts_repository.dart';
import 'package:tienda_al_dia/features/auth/domain/services/cashier_lookup.dart';
import 'package:tienda_al_dia/features/auth/domain/services/credential_validator.dart';
import 'package:tienda_al_dia/features/auth/domain/services/pin_hasher.dart';
import 'package:tienda_al_dia/features/auth/domain/services/session_guard.dart';
import 'package:tienda_al_dia/features/auth/domain/utils/either_extensions.dart';

class ChangeCashierPinUseCase {
  ChangeCashierPinUseCase({
    required AuthRepository repository,
    required SessionGuard guard,
    required PinHasher hasher,
    required LoginAttemptsRepository attemptsRepository,
  })  : _repository = repository,
        _guard = guard,
        _hasher = hasher,
        _attempts = attemptsRepository,
        _lookup = CashierLookup(repository);

  final AuthRepository _repository;
  final SessionGuard _guard;
  final PinHasher _hasher;
  final LoginAttemptsRepository _attempts;
  final CashierLookup _lookup;

  Future<Either<AuthFailure, AuthUser>> call({
    required String userId,
    required String pin,
    required String pinConfirmation,
  }) {
    return _guard.guarded<AuthUser>(Permission.manageUsers, (_) async {
      final invalid = CredentialValidator.pin(pin, pinConfirmation);
      if (invalid != null) return left(invalid);

      final target = await _lookup.find(userId);
      final failure = target.failureOrNull;
      if (failure != null) return left(failure);

      final pinHash = await _hasher.hash(pin);
      final updated = await _repository.updatePinHash(
        userId: userId,
        pinHash: pinHash,
      );
      if (updated.isRight()) await _attempts.clear(userId);
      return updated;
    });
  }
}
