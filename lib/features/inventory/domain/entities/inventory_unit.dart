import 'package:freezed_annotation/freezed_annotation.dart';

part 'inventory_unit.freezed.dart';

@freezed
abstract class InventoryUnit with _$InventoryUnit {
  const factory InventoryUnit({
    required String id,
    required String name,
    required String abbreviation,
    required bool allowDecimals,
  }) = _InventoryUnit;

  const InventoryUnit._();

  bool get isDiscrete => !allowDecimals;
}
