import 'package:freezed_annotation/freezed_annotation.dart';

part 'stock_movement.freezed.dart';

enum StockMovementType { entry, exit }

@freezed
abstract class StockMovement with _$StockMovement {
  /// [quantity] siempre está expresada en la unidad base de venta del producto.
  const factory StockMovement({
    required String productId,
    required StockMovementType type,
    required double quantity,
  }) = _StockMovement;
}
