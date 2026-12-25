import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/inventory_unit.dart';
import 'package:tienda_al_dia/features/inventory/domain/failures/inventory_failure.dart';
import 'package:tienda_al_dia/features/inventory/domain/services/unit_converter.dart';

class ConvertUnits {
  const ConvertUnits(this._converter);

  final UnitConverter _converter;

  Either<InventoryFailure, double> call(
    double quantity, {
    required InventoryUnit from,
    required InventoryUnit to,
  }) => _converter.convert(quantity, from: from, to: to);
}
