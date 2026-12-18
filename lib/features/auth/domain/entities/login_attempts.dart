class LoginAttempts {
  const LoginAttempts({this.failedCount = 0, this.lockedUntil});

  static const none = LoginAttempts();

  final int failedCount;
  final DateTime? lockedUntil;

  Duration remainingLock(DateTime now) {
    final until = lockedUntil;
    if (until == null || !until.isAfter(now)) return Duration.zero;
    return until.difference(now);
  }
}
