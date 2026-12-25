import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/inventory_unit.dart';
import 'package:tienda_al_dia/features/inventory/domain/failures/inventory_failure.dart';
import 'package:tienda_al_dia/features/inventory/domain/services/quantity_validator.dart';

class ValidateQuantity {
  const ValidateQuantity(this._validator);

  final QuantityValidator _validator;

  Either<InventoryFailure, double> call(
    double quantity,
    InventoryUnit unit, {
    bool requirePositive = false,
  }) => _validator.validate(quantity, unit, requirePositive: requirePositive);
}
