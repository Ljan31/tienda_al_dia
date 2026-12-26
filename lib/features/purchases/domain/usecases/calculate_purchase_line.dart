import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/inventory_unit.dart';
import 'package:tienda_al_dia/features/inventory/domain/services/quantity_validator.dart';
import 'package:tienda_al_dia/features/inventory/domain/services/unit_converter.dart';
import 'package:tienda_al_dia/features/inventory/domain/usecases/calculate_purchase_conversion.dart';
import 'package:tienda_al_dia/features/products/domain/entities/product.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/purchase_line.dart';
import 'package:tienda_al_dia/features/purchases/domain/failures/purchases_failure.dart';
import 'package:tienda_al_dia/features/purchases/domain/usecases/calculate_purchase_unit_cost.dart';
import 'package:tienda_al_dia/features/sales/domain/services/sale_money.dart';

/// Única fuente de cálculo para la vista previa y para el registro.
class CalculatePurchaseLine {
  const CalculatePurchaseLine(
    this._conversion, {
    UnitConverter converter = const UnitConverter(),
    QuantityValidator validator = const QuantityValidator(),
  }) : _converter = converter,
       _validator = validator;

  final CalculatePurchaseConversion _conversion;
  final UnitConverter _converter;
  final QuantityValidator _validator;

  /// Factor impuesto por las unidades, o `null` si es un empaque y lo define
  /// el usuario (caja, quintal, bolsa...).
  Either<PurchasesFailure, double?> fixedFactor(
    InventoryUnit purchaseUnit,
    InventoryUnit baseUnit,
  ) {
    if (purchaseUnit.id == baseUnit.id) return right(1);
    if (_converter.dimensionOf(purchaseUnit) == null) return right(null);
    return _converter
        .convert(1, from: purchaseUnit, to: baseUnit)
        .mapLeft((failure) => PurchaseUnitFailure(failure.message));
  }

  Either<PurchasesFailure, PurchaseLine> call({
    required Product product,
    required InventoryUnit purchaseUnit,
    required InventoryUnit baseUnit,
    required double packagesQuantity,
    required double conversionFactor,
    required double totalPackageCost,
  }) {
    if (!product.isActive) {
      return left(
        PurchaseProductFailure('"${product.name}" está desactivado.'),
      );
    }
    if (baseUnit.id != product.baseUnitId) {
      return left(
        const PurchaseUnitFailure('La unidad base del producto cambió.'),
      );
    }
    if (!totalPackageCost.isFinite ||
        totalPackageCost <= 0 ||
        SaleMoney.toCents(totalPackageCost) <= 0) {
      return left(const PurchaseCostFailure());
    }
    final cost = SaleMoney.round(totalPackageCost);

    return fixedFactor(purchaseUnit, baseUnit).flatMap((fixed) {
      if (fixed != null && (conversionFactor - fixed).abs() > 1e-9) {
        return left(
          PurchaseUnitFailure('El factor para estas unidades es $fixed.'),
        );
      }
      return _conversion(
            packagesQuantity: packagesQuantity,
            conversionFactor: conversionFactor,
            purchaseUnit: purchaseUnit,
            baseUnit: baseUnit,
          )
          .mapLeft<PurchasesFailure>(
            (failure) => PurchaseQuantityFailure(failure.message),
          )
          .flatMap(
            (conversion) => _validator
                .validate(
                  conversion.totalBaseQuantity,
                  baseUnit,
                  requirePositive: true,
                )
                .mapLeft<PurchasesFailure>(
                  (failure) => PurchaseQuantityFailure(failure.message),
                ),
          )
          .flatMap(
            (total) =>
                const CalculatePurchaseUnitCost()(
                  totalPackageCost: cost,
                  totalBaseQuantity: total,
                ).map(
                  (unitCost) => PurchaseLine(
                    productId: product.id,
                    productName: product.name,
                    purchaseUnit: purchaseUnit,
                    baseUnit: baseUnit,
                    packagesQuantity: packagesQuantity,
                    conversionFactor: conversionFactor,
                    totalBaseQuantity: total,
                    totalPackageCost: cost,
                    unitCost: unitCost,
                  ),
                ),
          );
    });
  }
}
