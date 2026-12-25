import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tienda_al_dia/core/database/database_provider.dart';
import 'package:tienda_al_dia/core/services/image_compression_service.dart';
import 'package:tienda_al_dia/core/services/local_image_storage_service.dart';
import 'package:tienda_al_dia/features/multimedia/data/datasources/image_local_datasource.dart';
import 'package:tienda_al_dia/features/multimedia/data/datasources/product_barcode_lookup_datasource.dart';
import 'package:tienda_al_dia/features/multimedia/data/repositories/barcode_repository_impl.dart';
import 'package:tienda_al_dia/features/multimedia/data/repositories/image_repository_impl.dart';
import 'package:tienda_al_dia/features/multimedia/domain/repositories/barcode_registry.dart';
import 'package:tienda_al_dia/features/multimedia/domain/repositories/image_repository.dart';
import 'package:tienda_al_dia/features/multimedia/domain/services/barcode_validator.dart';
import 'package:tienda_al_dia/features/multimedia/domain/services/image_validator.dart';
import 'package:tienda_al_dia/features/multimedia/domain/usecases/attach_product_image.dart';
import 'package:tienda_al_dia/features/multimedia/domain/usecases/capture_product_image.dart';
import 'package:tienda_al_dia/features/multimedia/domain/usecases/compress_product_image.dart';
import 'package:tienda_al_dia/features/multimedia/domain/usecases/delete_product_image.dart';
import 'package:tienda_al_dia/features/multimedia/domain/usecases/get_product_image.dart';
import 'package:tienda_al_dia/features/multimedia/domain/usecases/pick_product_image.dart';
import 'package:tienda_al_dia/features/multimedia/domain/usecases/save_product_image.dart';
import 'package:tienda_al_dia/features/multimedia/domain/usecases/validate_barcode.dart';

part 'multimedia_provider.g.dart';

@Riverpod(keepAlive: true)
Future<Directory> Function() documentsDirectory(Ref ref) =>
    getApplicationDocumentsDirectory;

@Riverpod(keepAlive: true)
LocalImageStorageService localImageStorageService(Ref ref) =>
    LocalImageStorageService(
      documentsDirectory: ref.watch(documentsDirectoryProvider),
    );

@Riverpod(keepAlive: true)
ImageCompressionService imageCompressionService(Ref ref) =>
    ImageCompressionService();

@Riverpod(keepAlive: true)
ImageRepository imageRepository(Ref ref) => ImageRepositoryImpl(
  ImagePickerLocalSource(),
  ref.watch(imageCompressionServiceProvider),
  ref.watch(localImageStorageServiceProvider),
);

@Riverpod(keepAlive: true)
PickProductImage pickProductImage(Ref ref) =>
    PickProductImage(ref.watch(imageRepositoryProvider));

@Riverpod(keepAlive: true)
CaptureProductImage captureProductImage(Ref ref) =>
    CaptureProductImage(ref.watch(imageRepositoryProvider));

@Riverpod(keepAlive: true)
CompressProductImage compressProductImage(Ref ref) => CompressProductImage(
  ref.watch(imageRepositoryProvider),
  const ImageValidator(),
);

@Riverpod(keepAlive: true)
SaveProductImage saveProductImage(Ref ref) =>
    SaveProductImage(ref.watch(imageRepositoryProvider));

@Riverpod(keepAlive: true)
GetProductImage getProductImage(Ref ref) =>
    GetProductImage(ref.watch(imageRepositoryProvider));

@Riverpod(keepAlive: true)
DeleteProductImage deleteProductImage(Ref ref) =>
    DeleteProductImage(ref.watch(imageRepositoryProvider));

@Riverpod(keepAlive: true)
AttachProductImage attachProductImage(Ref ref) => AttachProductImage(
  ref.watch(pickProductImageProvider),
  ref.watch(captureProductImageProvider),
  ref.watch(compressProductImageProvider),
  ref.watch(saveProductImageProvider),
);

@Riverpod(keepAlive: true)
BarcodeRegistry barcodeRegistry(Ref ref) => BarcodeRegistryImpl(
  ProductBarcodeLookupDatasource(ref.watch(appDatabaseProvider)),
);

@Riverpod(keepAlive: true)
ValidateBarcode validateBarcode(Ref ref) =>
    ValidateBarcode(const BarcodeValidator(), ref.watch(barcodeRegistryProvider));
