import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/permission.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/user_role.dart';

part 'auth_user.freezed.dart';

@freezed
abstract class AuthUser with _$AuthUser {
  const factory AuthUser({
    required String id,
    required String name,
    required UserRole role,
    required bool isActive,
    required bool hasPin,
  }) = _AuthUser;

  const AuthUser._();

  bool get isOwner => role == UserRole.owner;

  bool can(Permission permission) =>
      RolePermissions.of(role).contains(permission);
}
