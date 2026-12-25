import 'dart:io';

import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/core/services/image_compression_service.dart';
import 'package:tienda_al_dia/core/services/local_image_storage_service.dart';
import 'package:tienda_al_dia/features/multimedia/data/datasources/image_local_datasource.dart';
import 'package:tienda_al_dia/features/multimedia/data/models/product_image_model.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/compressed_image.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/image_origin.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/picked_image.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/product_image.dart';
import 'package:tienda_al_dia/features/multimedia/domain/failures/multimedia_failure.dart';
import 'package:tienda_al_dia/features/multimedia/domain/repositories/image_repository.dart';
import 'package:uuid/uuid.dart';

class ImageRepositoryImpl implements ImageRepository {
  ImageRepositoryImpl(
    this._picker,
    this._compression,
    this._storage, {
    String Function()? idGenerator,
    DateTime Function()? clock,
  }) : _newId = idGenerator ?? const Uuid().v4,
       _now = clock ?? DateTime.now;

  final ImagePickerSource _picker;
  final ImageCompressionService _compression;
  final LocalImageStorageService _storage;
  final String Function() _newId;
  final DateTime Function() _now;

  @override
  Future<Either<MultimediaFailure, PickedImage?>> pick(
    ImageOrigin origin,
  ) async {
    final String? path;
    try {
      path = await _picker.pick(origin);
    } on ImagePickerException catch (error) {
      return left(_mapPickerError(error.code));
    }
    if (path == null) return right(null);

    try {
      final file = File(path);
      if (!file.existsSync()) return left(const ImageNotFoundFailure());
      return right(PickedImage(path: path, sizeBytes: await file.length()));
    } on FileSystemException {
      return left(const ImageNotFoundFailure());
    }
  }

  @override
  Future<Either<MultimediaFailure, CompressedImage>> compress(
    PickedImage image,
  ) async {
    try {
      final result = await _compression.compress(image.path);
      return right(CompressedImage(bytes: result.bytes, quality: result.quality));
    } on ImageCompressionException {
      return left(const ImageCompressionFailure());
    }
  }

  @override
  Future<Either<MultimediaFailure, ProductImage>> save(
    CompressedImage image, {
    String? productId,
  }) async {
    final fileName = '${productId ?? _newId()}_${_now().millisecondsSinceEpoch}.jpg';
    try {
      final relativePath = await _storage.saveBytes(
        fileName: fileName,
        bytes: image.bytes,
      );
      return right(
        ProductImageModel(
          relativePath: relativePath,
          sizeBytes: image.sizeBytes,
        ).toEntity(),
      );
    } on ImageStorageException {
      return left(const ImageStorageFailure());
    }
  }

  @override
  Future<Either<MultimediaFailure, ProductImage?>> get(
    String relativePath,
  ) async {
    if (!_storage.isSafeRelativePath(relativePath)) {
      return left(const UnsafeImagePathFailure());
    }
    try {
      final file = await _storage.resolve(relativePath);
      if (file == null) return right(null);
      return right(
        ProductImageModel(
          relativePath: relativePath,
          sizeBytes: await file.length(),
        ).toEntity(),
      );
    } on ImageStorageException {
      return left(const ImageStorageFailure());
    } on FileSystemException {
      return left(const ImageStorageFailure());
    }
  }

  @override
  Future<Either<MultimediaFailure, bool>> delete(String relativePath) async {
    if (!_storage.isSafeRelativePath(relativePath)) {
      return left(const UnsafeImagePathFailure());
    }
    try {
      return right(await _storage.delete(relativePath));
    } on ImageStorageException {
      return left(const ImageStorageFailure());
    }
  }

  static MultimediaFailure _mapPickerError(String code) => switch (code) {
    'camera_access_denied' => MediaPermissionDeniedFailure(
      MediaPermission.camera,
    ),
    'photo_access_denied' => MediaPermissionDeniedFailure(
      MediaPermission.photos,
    ),
    'no_available_camera' => const ImagePickFailure(
      'Este dispositivo no tiene una cámara disponible.',
    ),
    _ => const ImagePickFailure(
      'No se pudo abrir el selector de imágenes. Intenta de nuevo.',
    ),
  };
}
