import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/products/domain/entities/user_role.dart';
import 'package:tienda_al_dia/features/products/domain/failures/product_failure.dart';

abstract interface class CurrentUserGateway {
  Future<Either<ProductFailure, UserRole>> currentRole();
}
