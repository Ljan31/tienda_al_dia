import 'package:tienda_al_dia/features/sales/domain/entities/sale_item.dart';
import 'package:tienda_al_dia/features/sales/domain/services/sale_money.dart';

class CalculateSaleProfit {
  const CalculateSaleProfit();

  double call(Iterable<SaleItem> items) =>
      SaleMoney.sum(items.map((item) => item.profit));
}
