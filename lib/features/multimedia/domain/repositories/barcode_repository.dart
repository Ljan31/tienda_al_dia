import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/scanned_barcode.dart';
import 'package:tienda_al_dia/features/multimedia/domain/failures/multimedia_failure.dart';

abstract interface class BarcodeRepository {
  /// Lecturas válidas (sin repetir la anterior consecutiva) y errores del
  /// escáner, incluidos los de permisos.
  Stream<Either<MultimediaFailure, ScannedBarcode>> watchScans();

  Future<void> pause();

  Future<void> resume();

  /// Olvida la última lectura y reanuda la cámara.
  Future<void> rescan();

  Future<void> stop();
}
