import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tienda_al_dia/core/database/database_provider.dart';
import 'package:tienda_al_dia/features/auth/data/repositories/drift_auth_repository.dart';
import 'package:tienda_al_dia/features/auth/data/repositories/file_login_attempts_repository.dart';
import 'package:tienda_al_dia/features/auth/data/repositories/in_memory_session_repository.dart';
import 'package:tienda_al_dia/features/auth/data/services/pbkdf2_pin_hasher.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/auth_user.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/setup_status.dart';
import 'package:tienda_al_dia/features/auth/domain/repositories/auth_repository.dart';
import 'package:tienda_al_dia/features/auth/domain/repositories/login_attempts_repository.dart';
import 'package:tienda_al_dia/features/auth/domain/repositories/session_repository.dart';
import 'package:tienda_al_dia/features/auth/domain/services/pin_hasher.dart';
import 'package:tienda_al_dia/features/auth/domain/services/session_guard.dart';
import 'package:tienda_al_dia/features/auth/domain/usecases/change_cashier_pin_use_case.dart';
import 'package:tienda_al_dia/features/auth/domain/usecases/create_cashier_use_case.dart';
import 'package:tienda_al_dia/features/auth/domain/usecases/get_login_users_use_case.dart';
import 'package:tienda_al_dia/features/auth/domain/usecases/get_setup_status_use_case.dart';
import 'package:tienda_al_dia/features/auth/domain/usecases/list_users_use_case.dart';
import 'package:tienda_al_dia/features/auth/domain/usecases/login_use_case.dart';
import 'package:tienda_al_dia/features/auth/domain/usecases/logout_use_case.dart';
import 'package:tienda_al_dia/features/auth/domain/usecases/rename_cashier_use_case.dart';
import 'package:tienda_al_dia/features/auth/domain/usecases/set_cashier_active_use_case.dart';
import 'package:tienda_al_dia/features/auth/domain/usecases/setup_owner_use_case.dart';

part 'auth_providers.g.dart';

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) =>
    DriftAuthRepository(ref.watch(appDatabaseProvider));

@Riverpod(keepAlive: true)
SessionRepository sessionRepository(Ref ref) => InMemorySessionRepository();

@Riverpod(keepAlive: true)
LoginAttemptsRepository loginAttemptsRepository(Ref ref) =>
    FileLoginAttemptsRepository();

@Riverpod(keepAlive: true)
PinHasher pinHasher(Ref ref) => const Pbkdf2PinHasher();

@Riverpod(keepAlive: true)
SessionGuard sessionGuard(Ref ref) =>
    SessionGuard(ref.watch(sessionRepositoryProvider));

@riverpod
GetSetupStatusUseCase getSetupStatusUseCase(Ref ref) =>
    GetSetupStatusUseCase(ref.watch(authRepositoryProvider));

@riverpod
SetupOwnerUseCase setupOwnerUseCase(Ref ref) => SetupOwnerUseCase(
      ref.watch(authRepositoryProvider),
      ref.watch(pinHasherProvider),
    );

@riverpod
GetLoginUsersUseCase getLoginUsersUseCase(Ref ref) =>
    GetLoginUsersUseCase(ref.watch(authRepositoryProvider));

@riverpod
LoginUseCase loginUseCase(Ref ref) => LoginUseCase(
      authRepository: ref.watch(authRepositoryProvider),
      sessionRepository: ref.watch(sessionRepositoryProvider),
      attemptsRepository: ref.watch(loginAttemptsRepositoryProvider),
      pinHasher: ref.watch(pinHasherProvider),
    );

@riverpod
LogoutUseCase logoutUseCase(Ref ref) =>
    LogoutUseCase(ref.watch(sessionRepositoryProvider));

@riverpod
ListUsersUseCase listUsersUseCase(Ref ref) => ListUsersUseCase(
      ref.watch(authRepositoryProvider),
      ref.watch(sessionGuardProvider),
    );

@riverpod
CreateCashierUseCase createCashierUseCase(Ref ref) => CreateCashierUseCase(
      repository: ref.watch(authRepositoryProvider),
      guard: ref.watch(sessionGuardProvider),
      hasher: ref.watch(pinHasherProvider),
    );

@riverpod
RenameCashierUseCase renameCashierUseCase(Ref ref) => RenameCashierUseCase(
      repository: ref.watch(authRepositoryProvider),
      guard: ref.watch(sessionGuardProvider),
    );

@riverpod
ChangeCashierPinUseCase changeCashierPinUseCase(Ref ref) =>
    ChangeCashierPinUseCase(
      repository: ref.watch(authRepositoryProvider),
      guard: ref.watch(sessionGuardProvider),
      hasher: ref.watch(pinHasherProvider),
      attemptsRepository: ref.watch(loginAttemptsRepositoryProvider),
    );

@riverpod
SetCashierActiveUseCase setCashierActiveUseCase(Ref ref) =>
    SetCashierActiveUseCase(
      repository: ref.watch(authRepositoryProvider),
      guard: ref.watch(sessionGuardProvider),
    );

@riverpod
Future<SetupStatus> setupStatus(Ref ref) async {
  final result = await ref.watch(getSetupStatusUseCaseProvider)();
  return result.fold<SetupStatus>(
    (failure) => throw StateError(failure.message),
    (status) => status,
  );
}

@riverpod
Future<List<AuthUser>> loginUsers(Ref ref) async {
  final result = await ref.watch(getLoginUsersUseCaseProvider)();
  return result.fold<List<AuthUser>>(
    (failure) => throw StateError(failure.message),
    (users) => users,
  );
}
