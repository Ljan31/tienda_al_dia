import 'package:tienda_al_dia/features/sales/domain/services/sale_money.dart';

class CalculateSaleTotal {
  const CalculateSaleTotal();

  double call(Iterable<double> subtotals) => SaleMoney.sum(subtotals);
}
