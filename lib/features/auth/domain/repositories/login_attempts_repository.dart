import 'package:tienda_al_dia/features/auth/domain/entities/login_attempts.dart';

abstract interface class LoginAttemptsRepository {
  Future<LoginAttempts> read(String userId);

  Future<void> write(String userId, LoginAttempts attempts);

  Future<void> clear(String userId);
}
