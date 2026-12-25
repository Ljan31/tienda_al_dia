import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tienda_al_dia/app/session/app_user.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/user_role.dart'
    as auth;
import 'package:tienda_al_dia/features/auth/presentation/controllers/session_controller.dart';

part 'session_providers.g.dart';

/// Único punto de contacto de la capa de aplicación con el estado de sesión
/// de Auth. Si Auth cambia sus nombres, solo se ajusta este archivo.
@riverpod
AppUser? currentAppUser(Ref ref) {
  final user = ref.watch(sessionControllerProvider);
  if (user == null) return null;
  return AppUser(
    name: user.name,
    role: user.role == auth.UserRole.owner ? AppRole.owner : AppRole.cashier,
  );
}

@riverpod
Future<void> Function() logout(Ref ref) =>
    () async => ref.read(sessionControllerProvider.notifier).logout();
