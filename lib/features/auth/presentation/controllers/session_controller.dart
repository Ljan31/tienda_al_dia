import 'package:fpdart/fpdart.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/auth_user.dart';
import 'package:tienda_al_dia/features/auth/domain/failures/auth_failure.dart';
import 'package:tienda_al_dia/features/auth/domain/utils/either_extensions.dart';
import 'package:tienda_al_dia/features/auth/presentation/providers/auth_providers.dart';

part 'session_controller.g.dart';

@Riverpod(keepAlive: true)
class SessionController extends _$SessionController {
  @override
  AuthUser? build() => ref.read(sessionRepositoryProvider).current;

  Future<Either<AuthFailure, AuthUser>> login({
    required String userId,
    required String pin,
  }) async {
    final result = await ref.read(loginUseCaseProvider)(
      userId: userId,
      pin: pin,
    );
    final user = result.valueOrNull;
    if (user != null) state = user;
    return result;
  }

  void logout() {
    ref.read(logoutUseCaseProvider)();
    state = null;
  }
}
