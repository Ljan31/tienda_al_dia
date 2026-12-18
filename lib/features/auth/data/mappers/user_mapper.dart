import 'package:tienda_al_dia/core/database/app_database.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/auth_user.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/user_credentials.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/user_role.dart';

extension UserRowMapper on UserRow {
  AuthUser toEntity() => AuthUser(
        id: id,
        name: name,
        role: UserRole.tryParse(role) ?? UserRole.cashier,
        isActive: isActive,
        hasPin: pinHash != null,
      );

  UserCredentials toCredentials() =>
      UserCredentials(user: toEntity(), pinHash: pinHash);
}
