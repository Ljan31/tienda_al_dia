import 'dart:math' as math;

import 'package:tienda_al_dia/features/auth/domain/entities/login_attempts.dart';

abstract final class LockoutPolicy {
  static const maxAttemptsBeforeLock = 5;
  static const baseLock = Duration(seconds: 30);
  static const maxLock = Duration(minutes: 15);

  static LoginAttempts registerFailure(LoginAttempts current, DateTime now) {
    final count = current.failedCount + 1;
    if (count < maxAttemptsBeforeLock) {
      return LoginAttempts(failedCount: count);
    }
    final exponent = math.min(count - maxAttemptsBeforeLock, 10);
    final seconds = baseLock.inSeconds * (1 << exponent);
    final lock = Duration(seconds: seconds);
    return LoginAttempts(
      failedCount: count,
      lockedUntil: now.add(lock > maxLock ? maxLock : lock),
    );
  }

  static int remainingAttempts(LoginAttempts attempts) =>
      math.max(0, maxAttemptsBeforeLock - attempts.failedCount);
}
