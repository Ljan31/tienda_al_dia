import 'package:tienda_al_dia/features/inventory/domain/services/quantity_precision.dart';

sealed class InventoryFailure implements Exception {
  const InventoryFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

final class InvalidQuantityFailure extends InventoryFailure {
  const InvalidQuantityFailure(super.message);
}

final class InvalidConversionFactorFailure extends InventoryFailure {
  const InvalidConversionFactorFailure(super.message);
}

final class IncompatibleUnitsFailure extends InventoryFailure {
  const IncompatibleUnitsFailure({required this.from, required this.to})
    : super('No se puede convertir de $from a $to.');

  final String from;
  final String to;
}

final class InsufficientStockFailure extends InventoryFailure {
  InsufficientStockFailure({
    required this.available,
    required this.requested,
    required this.unitAbbreviation,
  }) : super(
         'Stock insuficiente: disponible '
         '${QuantityPrecision.format(available)} $unitAbbreviation, '
         'solicitado ${QuantityPrecision.format(requested)} $unitAbbreviation.',
       );

  final double available;
  final double requested;
  final String unitAbbreviation;
}

final class InventoryProductNotFoundFailure extends InventoryFailure {
  const InventoryProductNotFoundFailure() : super('El producto no existe.');
}

final class InventoryUnitNotFoundFailure extends InventoryFailure {
  const InventoryUnitNotFoundFailure() : super('La unidad no existe.');
}

final class InventoryStorageFailure extends InventoryFailure {
  const InventoryStorageFailure()
    : super('No se pudo acceder a los datos locales. Intenta de nuevo.');
}
