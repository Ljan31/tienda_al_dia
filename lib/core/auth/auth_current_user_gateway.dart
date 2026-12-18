import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/user_role.dart'
    as auth;
import 'package:tienda_al_dia/features/auth/presentation/controllers/session_controller.dart';
import 'package:tienda_al_dia/features/products/domain/entities/user_role.dart';
import 'package:tienda_al_dia/features/products/domain/failures/product_failure.dart';
import 'package:tienda_al_dia/features/products/domain/repositories/current_user_gateway.dart';

class AuthCurrentUserGateway implements CurrentUserGateway {
  const AuthCurrentUserGateway(this._ref);

  final Ref _ref;

  @override
  Future<Either<ProductFailure, UserRole>> currentRole() async {
    final user = _ref.read(sessionControllerProvider);
    if (user == null) {
      return left(const ProductPermissionFailure());
    }
    return right(
      user.role == auth.UserRole.owner ? UserRole.owner : UserRole.cashier,
    );
  }
}
