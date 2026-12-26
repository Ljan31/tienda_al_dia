import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/permission.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/stock_movement.dart';
import 'package:tienda_al_dia/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:tienda_al_dia/features/inventory/domain/usecases/apply_stock_movement.dart';
import 'package:tienda_al_dia/features/products/domain/failures/product_failure.dart';
import 'package:tienda_al_dia/features/products/domain/repositories/products_repository.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/purchase_line.dart';
import 'package:tienda_al_dia/features/purchases/domain/entities/register_purchase_params.dart';
import 'package:tienda_al_dia/features/purchases/domain/failures/purchases_failure.dart';
import 'package:tienda_al_dia/features/purchases/domain/repositories/purchases_repository.dart';
import 'package:tienda_al_dia/features/purchases/domain/services/purchases_authorizer.dart';
import 'package:tienda_al_dia/features/purchases/domain/usecases/calculate_purchase_line.dart';
import 'package:tienda_al_dia/features/sales/domain/services/sale_money.dart';

class RegisterPurchase {
  const RegisterPurchase({
    required PurchasesRepository purchases,
    required ProductsRepository products,
    required InventoryRepository inventory,
    required PurchasesAuthorizer authorizer,
    required CalculatePurchaseLine calculateLine,
    required ApplyStockMovement applyStock,
  }) : _purchases = purchases,
       _products = products,
       _inventory = inventory,
       _authorizer = authorizer,
       _calculateLine = calculateLine,
       _applyStock = applyStock;

  final PurchasesRepository _purchases;
  final ProductsRepository _products;
  final InventoryRepository _inventory;
  final PurchasesAuthorizer _authorizer;
  final CalculatePurchaseLine _calculateLine;
  final ApplyStockMovement _applyStock;

  /// Devuelve el id de la compra. Si un producto se repite, su
  /// `purchasePrice` queda con el costo de la última línea.
  Future<Either<PurchasesFailure, String>> call(
    RegisterPurchaseParams params,
  ) async {
    final auth = await _authorizer.require(Permission.registerPurchases);
    switch (auth) {
      case Left(value: final failure):
        return left(failure);
      case Right(value: final user) when user.id != params.userId:
        return left(const PurchaseUnauthorizedFailure());
      case Right():
        break;
    }
    if (params.items.isEmpty) return left(const EmptyPurchaseFailure());

    return _purchases.atomically(() => _register(params));
  }

  Future<Either<PurchasesFailure, String>> _register(
    RegisterPurchaseParams params,
  ) async {
    final lines = <PurchaseLine>[];
    for (final item in params.items) {
      switch (await _buildLine(item)) {
        case Left(value: final failure):
          return left(failure);
        case Right(value: final line):
          lines.add(line);
      }
    }

    final supplier = params.supplierName?.trim();
    final saved = await _purchases.save(
      userId: params.userId,
      supplierName: supplier == null || supplier.isEmpty ? null : supplier,
      totalCost: SaleMoney.sum(lines.map((line) => line.totalPackageCost)),
      lines: lines,
    );
    switch (saved) {
      case Left(value: final failure):
        return left(failure);
      case Right(value: final purchaseId):
        for (final line in lines) {
          final moved = await _applyStock(
            StockMovement(
              productId: line.productId,
              type: StockMovementType.entry,
              quantity: line.totalBaseQuantity,
            ),
          );
          if (moved case Left(value: final failure)) {
            return left(PurchaseQuantityFailure(failure.message));
          }
          final priced = await _purchases.updatePurchasePrice(
            line.productId,
            line.unitCost,
          );
          if (priced case Left(value: final failure)) return left(failure);
        }
        return right(purchaseId);
    }
  }

  Future<Either<PurchasesFailure, PurchaseLine>> _buildLine(
    RegisterPurchaseItemParams item,
  ) async {
    final found = await _products.getProductById(item.productId);
    final product = found.toNullable();
    if (product == null) {
      return left(
        found.getLeft().toNullable() is ProductNotFoundFailure
            ? const PurchaseProductFailure('Un producto ya no existe.')
            : const PurchaseStorageFailure(),
      );
    }
    final purchaseUnit = (await _inventory.getUnitById(item.purchaseUnitId))
        .toNullable();
    final baseUnit = (await _inventory.getUnitById(item.expectedBaseUnitId))
        .toNullable();
    if (purchaseUnit == null || baseUnit == null) {
      return left(const PurchaseUnitFailure('La unidad no existe.'));
    }
    return _calculateLine(
      product: product,
      purchaseUnit: purchaseUnit,
      baseUnit: baseUnit,
      packagesQuantity: item.packagesQuantity,
      conversionFactor: item.conversionFactor,
      totalPackageCost: item.totalPackageCost,
    );
  }
}
