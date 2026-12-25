import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/inventory_unit.dart';
import 'package:tienda_al_dia/features/inventory/domain/failures/inventory_failure.dart';

enum MeasureDimension { mass, volume }

typedef _Measure = ({MeasureDimension dimension, double toBase});

class UnitConverter {
  const UnitConverter();

  // Base de masa: gramo. Base de volumen: mililitro.
  static const Map<String, _Measure> _measures = {
    'g': (dimension: MeasureDimension.mass, toBase: 1.0),
    'kg': (dimension: MeasureDimension.mass, toBase: 1000.0),
    'lb': (dimension: MeasureDimension.mass, toBase: 453.59237),
    'ml': (dimension: MeasureDimension.volume, toBase: 1.0),
    'l': (dimension: MeasureDimension.volume, toBase: 1000.0),
  };

  MeasureDimension? dimensionOf(InventoryUnit unit) =>
      _measures[unit.abbreviation.toLowerCase()]?.dimension;

  bool areCompatible(InventoryUnit from, InventoryUnit to) {
    if (from.id == to.id) return true;
    final fromDimension = dimensionOf(from);
    return fromDimension != null && fromDimension == dimensionOf(to);
  }

  Either<InventoryFailure, double> convert(
    double quantity, {
    required InventoryUnit from,
    required InventoryUnit to,
  }) {
    if (!quantity.isFinite || quantity < 0) {
      return left(
        const InvalidQuantityFailure('La cantidad a convertir no es válida.'),
      );
    }
    if (from.id == to.id) return right(quantity);

    final source = _measures[from.abbreviation.toLowerCase()];
    final target = _measures[to.abbreviation.toLowerCase()];
    if (source == null ||
        target == null ||
        source.dimension != target.dimension) {
      return left(
        IncompatibleUnitsFailure(from: from.abbreviation, to: to.abbreviation),
      );
    }
    return right(quantity * source.toBase / target.toBase);
  }
}
