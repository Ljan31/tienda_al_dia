import 'package:tienda_al_dia/features/auth/domain/entities/auth_user.dart';

class UserCredentials {
  const UserCredentials({required this.user, required this.pinHash});

  final AuthUser user;
  final String? pinHash;
}
