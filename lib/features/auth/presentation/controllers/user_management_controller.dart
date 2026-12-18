import 'package:fpdart/fpdart.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/auth_user.dart';
import 'package:tienda_al_dia/features/auth/domain/failures/auth_failure.dart';
import 'package:tienda_al_dia/features/auth/presentation/providers/auth_providers.dart';

part 'user_management_controller.g.dart';

@riverpod
class UserManagementController extends _$UserManagementController {
  @override
  Future<List<AuthUser>> build() async {
    final result = await ref.watch(listUsersUseCaseProvider)();
    return result.fold<List<AuthUser>>(
      (failure) => throw StateError(failure.message),
      (users) => users,
    );
  }

  Future<Either<AuthFailure, AuthUser>> createCashier({
    required String name,
    required String pin,
    required String pinConfirmation,
  }) =>
      _refreshOnSuccess(
        ref.read(createCashierUseCaseProvider)(
          name: name,
          pin: pin,
          pinConfirmation: pinConfirmation,
        ),
      );

  Future<Either<AuthFailure, AuthUser>> rename({
    required String userId,
    required String name,
  }) =>
      _refreshOnSuccess(
        ref.read(renameCashierUseCaseProvider)(userId: userId, name: name),
      );

  Future<Either<AuthFailure, AuthUser>> changePin({
    required String userId,
    required String pin,
    required String pinConfirmation,
  }) =>
      _refreshOnSuccess(
        ref.read(changeCashierPinUseCaseProvider)(
          userId: userId,
          pin: pin,
          pinConfirmation: pinConfirmation,
        ),
      );

  Future<Either<AuthFailure, AuthUser>> setActive({
    required String userId,
    required bool isActive,
  }) =>
      _refreshOnSuccess(
        ref.read(setCashierActiveUseCaseProvider)(
          userId: userId,
          isActive: isActive,
        ),
      );

  Future<Either<AuthFailure, AuthUser>> _refreshOnSuccess(
    Future<Either<AuthFailure, AuthUser>> action,
  ) async {
    final result = await action;
    if (result.isRight()) ref.invalidateSelf();
    return result;
  }
}
