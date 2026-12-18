import 'package:tienda_al_dia/features/products/domain/entities/user_role.dart';
import 'package:tienda_al_dia/features/products/domain/failures/product_failure.dart';
import 'package:tienda_al_dia/features/products/domain/repositories/current_user_gateway.dart';

class ProductPermissions {
  const ProductPermissions(this._gateway);

  final CurrentUserGateway _gateway;

  Future<ProductFailure?> ownerDenial() async {
    final role = await _gateway.currentRole();
    return role.fold<ProductFailure?>(
      (failure) => failure,
      (value) => value == UserRole.owner ? null : const ProductPermissionFailure(),
    );
  }
}
