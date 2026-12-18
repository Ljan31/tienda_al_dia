import 'package:tienda_al_dia/features/auth/domain/entities/user_role.dart';

enum Permission {
  manageUsers,
  manageProducts,
  viewProducts,
  registerPurchases,
  accessPos,
  registerSales,
  viewAllSales,
  viewOwnSales,
  viewReports,
  manageBackups,
  manageSettings,
}

abstract final class RolePermissions {
  static const Set<Permission> _cashier = {
    Permission.viewProducts,
    Permission.accessPos,
    Permission.registerSales,
    Permission.viewOwnSales,
  };

  static final Set<Permission> _owner = Permission.values.toSet();

  static Set<Permission> of(UserRole role) => switch (role) {
        UserRole.owner => _owner,
        UserRole.cashier => _cashier,
      };
}
