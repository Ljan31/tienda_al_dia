import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/scanned_barcode.dart';
import 'package:tienda_al_dia/features/multimedia/domain/failures/multimedia_failure.dart';
import 'package:tienda_al_dia/features/multimedia/domain/repositories/barcode_repository.dart';

class ScanBarcode {
  const ScanBarcode(this._repository);

  final BarcodeRepository _repository;

  Stream<Either<MultimediaFailure, ScannedBarcode>> call() =>
      _repository.watchScans();
}
