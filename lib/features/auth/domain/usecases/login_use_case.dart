import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/auth_user.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/login_attempts.dart';
import 'package:tienda_al_dia/features/auth/domain/failures/auth_failure.dart';
import 'package:tienda_al_dia/features/auth/domain/repositories/auth_repository.dart';
import 'package:tienda_al_dia/features/auth/domain/repositories/login_attempts_repository.dart';
import 'package:tienda_al_dia/features/auth/domain/repositories/session_repository.dart';
import 'package:tienda_al_dia/features/auth/domain/services/lockout_policy.dart';
import 'package:tienda_al_dia/features/auth/domain/services/pin_hasher.dart';
import 'package:tienda_al_dia/features/auth/domain/utils/either_extensions.dart';

class LoginUseCase {
  LoginUseCase({
    required AuthRepository authRepository,
    required SessionRepository sessionRepository,
    required LoginAttemptsRepository attemptsRepository,
    required PinHasher pinHasher,
    DateTime Function() clock = DateTime.now,
  })  : _auth = authRepository,
        _session = sessionRepository,
        _attempts = attemptsRepository,
        _hasher = pinHasher,
        _clock = clock;

  final AuthRepository _auth;
  final SessionRepository _session;
  final LoginAttemptsRepository _attempts;
  final PinHasher _hasher;
  final DateTime Function() _clock;

  Future<Either<AuthFailure, AuthUser>> call({
    required String userId,
    required String pin,
  }) async {
    if (pin.isEmpty) {
      return left(
        const ValidationFailure(AuthField.pin, 'Ingresa tu PIN.'),
      );
    }

    final attempts = await _attempts.read(userId);
    final lock = attempts.remainingLock(_clock());
    if (lock > Duration.zero) return left(LockedOutFailure(lock));

    final credentialsResult = await _auth.getCredentials(userId);
    final failure = credentialsResult.failureOrNull;
    if (failure != null) return left(failure);

    final credentials = credentialsResult.valueOrNull!;
    final user = credentials.user;
    if (!user.isActive) return left(const UserInactiveFailure());

    final storedHash = credentials.pinHash;
    if (storedHash == null) return left(const PinNotConfiguredFailure());

    final matches = await _hasher.verify(pin: pin, storedHash: storedHash);
    if (!matches) return left(await _registerFailure(userId, attempts));

    await _attempts.clear(userId);
    _session.start(user);
    return right(user);
  }

  Future<AuthFailure> _registerFailure(
    String userId,
    LoginAttempts previous,
  ) async {
    final now = _clock();
    final updated = LockoutPolicy.registerFailure(previous, now);
    await _attempts.write(userId, updated);

    final lock = updated.remainingLock(now);
    if (lock > Duration.zero) return LockedOutFailure(lock);
    return InvalidPinFailure(LockoutPolicy.remainingAttempts(updated));
  }
}
