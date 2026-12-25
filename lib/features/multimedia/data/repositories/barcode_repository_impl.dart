import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/multimedia/data/datasources/barcode_scanner_datasource.dart';
import 'package:tienda_al_dia/features/multimedia/data/datasources/product_barcode_lookup_datasource.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/scanned_barcode.dart';
import 'package:tienda_al_dia/features/multimedia/domain/failures/multimedia_failure.dart';
import 'package:tienda_al_dia/features/multimedia/domain/repositories/barcode_registry.dart';
import 'package:tienda_al_dia/features/multimedia/domain/repositories/barcode_repository.dart';
import 'package:tienda_al_dia/features/multimedia/domain/services/barcode_scan_session.dart';

class BarcodeRepositoryImpl implements BarcodeRepository {
  BarcodeRepositoryImpl(this._source, this._session);

  final BarcodeScannerSource _source;
  final BarcodeScanSession _session;

  @override
  Stream<Either<MultimediaFailure, ScannedBarcode>> watchScans() {
    late final StreamController<Either<MultimediaFailure, ScannedBarcode>>
    controller;
    StreamSubscription<void>? detections;
    StreamSubscription<void>? issues;

    controller = StreamController(
      onListen: () {
        detections = _source.detections.listen((raw) {
          final result = _session.process(raw);
          if (result != null) controller.add(result);
        });
        issues = _source.issues.listen((failure) => controller.add(left(failure)));
      },
      onCancel: () async {
        await detections?.cancel();
        await issues?.cancel();
      },
    );
    return controller.stream;
  }

  @override
  Future<void> pause() => _source.stop();

  @override
  Future<void> resume() => _source.start();

  @override
  Future<void> rescan() {
    _session.reset();
    return _source.start();
  }

  @override
  Future<void> stop() => _source.stop();
}

class BarcodeRegistryImpl implements BarcodeRegistry {
  const BarcodeRegistryImpl(this._datasource);

  final ProductBarcodeLookupDatasource _datasource;

  @override
  Future<Either<MultimediaFailure, String?>> findProductIdByBarcode(
    String barcode,
  ) async {
    try {
      return right(await _datasource.findProductId(barcode));
    } on Exception {
      return left(const BarcodeLookupFailure());
    }
  }
}
