import 'package:tienda_al_dia/core/database/app_database.dart';
import 'package:tienda_al_dia/features/sales/data/datasources/sales_local_datasource.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/payment_method.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/sale.dart';
import 'package:tienda_al_dia/features/sales/domain/entities/sale_item.dart';

extension SaleRowMapper on SaleRow {
  Sale toEntity(Iterable<SaleItemWithName> items) => Sale(
    id: id,
    userId: userId,
    createdAt: createdAt,
    totalAmount: totalAmount,
    totalProfit: totalProfit,
    paymentMethod: PaymentMethod.fromCode(paymentMethod),
    items: [
      for (final (:item, :productName) in items)
        SaleItem(
          productId: item.productId,
          productName: productName,
          quantity: item.quantity,
          unitPrice: item.unitPrice,
          unitCost: item.unitCost,
          subtotal: item.subtotal,
        ),
    ],
  );
}
