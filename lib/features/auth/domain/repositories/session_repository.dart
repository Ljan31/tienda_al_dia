import 'package:tienda_al_dia/features/auth/domain/entities/auth_user.dart';

abstract interface class SessionRepository {
  AuthUser? get current;

  void start(AuthUser user);

  void clear();
}
