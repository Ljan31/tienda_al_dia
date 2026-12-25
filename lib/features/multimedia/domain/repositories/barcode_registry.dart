import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/multimedia/domain/failures/multimedia_failure.dart';

abstract interface class BarcodeRegistry {
  /// Id del producto que ya usa [barcode], o `null` si está libre.
  Future<Either<MultimediaFailure, String?>> findProductIdByBarcode(
    String barcode,
  );
}
