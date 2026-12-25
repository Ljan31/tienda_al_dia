import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tienda_al_dia/core/database/database_provider.dart';
import 'package:tienda_al_dia/features/inventory/data/datasources/inventory_local_datasource.dart';
import 'package:tienda_al_dia/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:tienda_al_dia/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:tienda_al_dia/features/inventory/domain/services/quantity_validator.dart';
import 'package:tienda_al_dia/features/inventory/domain/services/unit_converter.dart';
import 'package:tienda_al_dia/features/inventory/domain/usecases/apply_stock_movement.dart';
import 'package:tienda_al_dia/features/inventory/domain/usecases/calculate_base_quantity.dart';
import 'package:tienda_al_dia/features/inventory/domain/usecases/calculate_purchase_conversion.dart';
import 'package:tienda_al_dia/features/inventory/domain/usecases/calculate_stock_after_entry.dart';
import 'package:tienda_al_dia/features/inventory/domain/usecases/calculate_stock_after_exit.dart';
import 'package:tienda_al_dia/features/inventory/domain/usecases/check_stock_availability.dart';
import 'package:tienda_al_dia/features/inventory/domain/usecases/convert_units.dart';
import 'package:tienda_al_dia/features/inventory/domain/usecases/get_stock_status.dart';
import 'package:tienda_al_dia/features/inventory/domain/usecases/validate_quantity.dart';

part 'inventory_provider.g.dart';

@Riverpod(keepAlive: true)
InventoryRepository inventoryRepository(Ref ref) => InventoryRepositoryImpl(
  InventoryLocalDatasource(ref.watch(appDatabaseProvider)),
);

@Riverpod(keepAlive: true)
QuantityValidator quantityValidator(Ref ref) => const QuantityValidator();

@Riverpod(keepAlive: true)
UnitConverter unitConverter(Ref ref) => const UnitConverter();

@Riverpod(keepAlive: true)
ValidateQuantity validateQuantity(Ref ref) =>
    ValidateQuantity(ref.watch(quantityValidatorProvider));

@Riverpod(keepAlive: true)
ConvertUnits convertUnits(Ref ref) =>
    ConvertUnits(ref.watch(unitConverterProvider));

@Riverpod(keepAlive: true)
CalculateBaseQuantity calculateBaseQuantity(Ref ref) =>
    CalculateBaseQuantity(ref.watch(quantityValidatorProvider));

@Riverpod(keepAlive: true)
CalculatePurchaseConversion calculatePurchaseConversion(Ref ref) =>
    CalculatePurchaseConversion(ref.watch(calculateBaseQuantityProvider));

@Riverpod(keepAlive: true)
CheckStockAvailability checkStockAvailability(Ref ref) =>
    CheckStockAvailability(ref.watch(quantityValidatorProvider));

@Riverpod(keepAlive: true)
CalculateStockAfterEntry calculateStockAfterEntry(Ref ref) =>
    CalculateStockAfterEntry(ref.watch(quantityValidatorProvider));

@Riverpod(keepAlive: true)
CalculateStockAfterExit calculateStockAfterExit(Ref ref) =>
    CalculateStockAfterExit(ref.watch(checkStockAvailabilityProvider));

@Riverpod(keepAlive: true)
GetStockStatus getStockStatus(Ref ref) => const GetStockStatus();

@Riverpod(keepAlive: true)
ApplyStockMovement applyStockMovement(Ref ref) => ApplyStockMovement(
  ref.watch(inventoryRepositoryProvider),
  ref.watch(calculateStockAfterEntryProvider),
  ref.watch(calculateStockAfterExitProvider),
);
