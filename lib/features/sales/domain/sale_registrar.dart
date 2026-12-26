import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/sales/domain/failures/sales_failure.dart';
import 'package:tienda_al_dia/features/sales/domain/sale_request.dart';

/// Contrato entre el POS (Equipo 1) y el registro de ventas (Equipo 2).
abstract interface class SaleRegistrar {
  /// Devuelve el id de la venta registrada. Debe ser atómico: ante un `Left`
  /// no queda ningún cambio persistido.
  Future<Either<SalesFailure, String>> register(SaleRequest request);
}
