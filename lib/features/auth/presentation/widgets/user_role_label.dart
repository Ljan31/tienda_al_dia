import 'package:tienda_al_dia/features/auth/domain/entities/user_role.dart';

extension UserRoleLabel on UserRole {
  String get label => switch (this) {
        UserRole.owner => 'Propietario',
        UserRole.cashier => 'Cajero',
      };
}
