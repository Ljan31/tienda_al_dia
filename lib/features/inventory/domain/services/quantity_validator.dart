import 'dart:math' as math;

import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/inventory_unit.dart';
import 'package:tienda_al_dia/features/inventory/domain/failures/inventory_failure.dart';
import 'package:tienda_al_dia/features/inventory/domain/services/quantity_precision.dart';

class QuantityValidator {
  const QuantityValidator({
    this.maxFractionDigits = QuantityPrecision.maxInputFractionDigits,
  });

  final int maxFractionDigits;

  Either<InventoryFailure, double> validate(
    double quantity,
    InventoryUnit unit, {
    bool requirePositive = false,
  }) {
    if (!quantity.isFinite) {
      return left(const InvalidQuantityFailure('La cantidad no es un número válido.'));
    }
    if (quantity < 0) {
      return left(const InvalidQuantityFailure('La cantidad no puede ser negativa.'));
    }
    if (requirePositive && quantity == 0) {
      return left(const InvalidQuantityFailure('La cantidad debe ser mayor que cero.'));
    }
    if (unit.isDiscrete) {
      if (quantity != quantity.truncateToDouble()) {
        return left(
          InvalidQuantityFailure(
            '${unit.name} (${unit.abbreviation}) solo admite cantidades enteras.',
          ),
        );
      }
    } else if (!_hasValidPrecision(quantity)) {
      return left(
        InvalidQuantityFailure(
          'La cantidad admite hasta $maxFractionDigits decimales.',
        ),
      );
    }
    return right(quantity);
  }

  Either<InventoryFailure, double> validateStock(double stock) => stock.isFinite
      ? right(stock)
      : left(const InvalidQuantityFailure('El stock actual no es un número válido.'));

  bool _hasValidPrecision(double quantity) {
    final scale = math.pow(10, maxFractionDigits).toDouble();
    final scaled = quantity * scale;
    final tolerance = 1e-9 * math.max(1, scaled.abs());
    return (scaled - scaled.roundToDouble()).abs() <= tolerance;
  }
}
