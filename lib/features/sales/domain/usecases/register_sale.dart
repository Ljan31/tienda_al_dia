import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/permission.dart';
import 'package:tienda_al_dia/features/inventory/domain/entities/stock_movement.dart';
import 'package:tienda_al_dia/features/inventory/domain/failures/inventory_failure.dart';
import 'package:tienda_al_dia/features/inventory/domain/usecases/apply_stock_movement.dart';
import 'package:tienda_al_dia/features/inventory/domain/usecases/check_stock_availability.dart';
import 'package:tienda_al_dia/features/products/domain/failures/product_failure.dart';
import 'package:tienda_al_dia/features/products/domain/repositories/products_repository.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/register_sale_params.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/sale_item.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/sale_receipt.dart';
import 'package:tienda_al_dia/features/sales/domain/failures/sales_failure.dart';
import 'package:tienda_al_dia/features/sales/domain/repositories/sales_repository.dart';
import 'package:tienda_al_dia/features/sales/domain/services/sale_money.dart';
import 'package:tienda_al_dia/features/sales/domain/services/sale_unit.dart';
import 'package:tienda_al_dia/features/sales/domain/services/sales_authorizer.dart';
import 'package:tienda_al_dia/features/sales/domain/usecases/calculate_change.dart';
import 'package:tienda_al_dia/features/sales/domain/usecases/calculate_sale_profit.dart';
import 'package:tienda_al_dia/features/sales/domain/usecases/calculate_sale_total.dart';

class RegisterSale {
  const RegisterSale({
    required SalesRepository sales,
    required ProductsRepository products,
    required SalesAuthorizer authorizer,
    required CheckStockAvailability checkStock,
    required ApplyStockMovement applyStock,
  }) : _sales = sales,
       _products = products,
       _authorizer = authorizer,
       _checkStock = checkStock,
       _applyStock = applyStock;

  final SalesRepository _sales;
  final ProductsRepository _products;
  final SalesAuthorizer _authorizer;
  final CheckStockAvailability _checkStock;
  final ApplyStockMovement _applyStock;

  Future<Either<SalesFailure, SaleReceipt>> call(
    RegisterSaleParams params,
  ) async {
    final auth = await _authorizer.require(Permission.registerSales);
    switch (auth) {
      case Left(value: final failure):
        return left(failure);
      case Right(value: final user) when user.id != params.userId:
        return left(const SaleUnauthorizedFailure());
      case Right():
        break;
    }

    if (params.items.isEmpty) return left(const EmptySaleFailure());
    final ids = {for (final item in params.items) item.productId};
    if (ids.length != params.items.length) {
      return left(const SaleQuantityFailure('Hay productos repetidos.'));
    }

    return _sales.atomically(() => _register(params));
  }

  Future<Either<SalesFailure, SaleReceipt>> _register(
    RegisterSaleParams params,
  ) async {
    final items = <SaleItem>[];
    for (final request in params.items) {
      switch (await _buildItem(request)) {
        case Left(value: final failure):
          return left(failure);
        case Right(value: final item):
          items.add(item);
      }
    }

    final total = const CalculateSaleTotal()(items.map((i) => i.subtotal));
    final profit = const CalculateSaleProfit()(items);
    final payment = const CalculateChange()(
      method: params.paymentMethod,
      total: total,
      amountReceived: params.amountReceived,
    );
    final double? change;
    switch (payment) {
      case Left(value: final failure):
        return left(failure);
      case Right(:final value):
        change = value;
    }

    final saved = await _sales.save(
      userId: params.userId,
      paymentMethod: params.paymentMethod,
      totalAmount: total,
      totalProfit: profit,
      items: items,
    );
    switch (saved) {
      case Left(value: final failure):
        return left(failure);
      case Right(value: final sale):
        for (final item in items) {
          final moved = await _applyStock(
            StockMovement(
              productId: item.productId,
              type: StockMovementType.exit,
              quantity: item.quantity,
            ),
          );
          if (moved case Left(value: final failure)) {
            return left(_fromInventory(failure, item.productId));
          }
        }
        return right(
          SaleReceipt(
            saleId: sale.id,
            total: total,
            profit: profit,
            change: change,
            createdAt: sale.createdAt,
          ),
        );
    }
  }

  Future<Either<SalesFailure, SaleItem>> _buildItem(
    RegisterSaleItemParams request,
  ) async {
    final found = await _products.getProductById(request.productId);
    switch (found) {
      case Left(value: ProductNotFoundFailure()):
        return left(SaleProductNotFoundFailure(request.productId));
      case Left():
        return left(const SaleStorageFailure());
      case Right(value: final product):
        if (!product.isActive) {
          return left(InactiveSaleProductFailure(product.id, product.name));
        }
        final expected = request.expectedUnitPrice;
        if (expected != null &&
            SaleMoney.toCents(expected) !=
                SaleMoney.toCents(product.salePrice)) {
          return left(SalePriceChangedFailure(product.id, product.name));
        }
        return _checkStock(
              currentStock: product.stock,
              requestedQuantity: request.quantity,
              baseUnit: product.saleUnit,
            )
            .mapLeft((failure) => _fromInventory(failure, product.id))
            .map(
              (_) => SaleItem(
                productId: product.id,
                productName: product.name,
                quantity: request.quantity,
                unitPrice: product.salePrice,
                unitCost: product.purchasePrice,
                subtotal: SaleMoney.subtotal(
                  product.salePrice,
                  request.quantity,
                ),
              ),
            );
    }
  }

  SalesFailure _fromInventory(InventoryFailure failure, String productId) =>
      switch (failure) {
        InsufficientStockFailure() => SaleStockFailure(failure.message),
        InvalidQuantityFailure() => SaleQuantityFailure(failure.message),
        InventoryProductNotFoundFailure() => SaleProductNotFoundFailure(
          productId,
        ),
        _ => const SaleStorageFailure(),
      };
}
