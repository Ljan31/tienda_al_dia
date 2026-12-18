import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/auth_user.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/permission.dart';
import 'package:tienda_al_dia/features/auth/domain/failures/auth_failure.dart';
import 'package:tienda_al_dia/features/auth/domain/repositories/auth_repository.dart';
import 'package:tienda_al_dia/features/auth/domain/services/cashier_lookup.dart';
import 'package:tienda_al_dia/features/auth/domain/services/session_guard.dart';
import 'package:tienda_al_dia/features/auth/domain/utils/either_extensions.dart';

class SetCashierActiveUseCase {
  SetCashierActiveUseCase({
    required AuthRepository repository,
    required SessionGuard guard,
  })  : _repository = repository,
        _guard = guard,
        _lookup = CashierLookup(repository);

  final AuthRepository _repository;
  final SessionGuard _guard;
  final CashierLookup _lookup;

  Future<Either<AuthFailure, AuthUser>> call({
    required String userId,
    required bool isActive,
  }) {
    return _guard.guarded<AuthUser>(Permission.manageUsers, (_) async {
      final target = await _lookup.find(userId);
      final failure = target.failureOrNull;
      if (failure != null) return left(failure);

      return _repository.setActive(userId: userId, isActive: isActive);
    });
  }
}
