import 'package:tienda_al_dia/features/auth/domain/entities/auth_user.dart';
import 'package:tienda_al_dia/features/auth/domain/repositories/session_repository.dart';

class InMemorySessionRepository implements SessionRepository {
  AuthUser? _current;

  @override
  AuthUser? get current => _current;

  @override
  void start(AuthUser user) => _current = user;

  @override
  void clear() => _current = null;
}
