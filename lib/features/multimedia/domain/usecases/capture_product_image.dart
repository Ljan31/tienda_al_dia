import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/image_origin.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/picked_image.dart';
import 'package:tienda_al_dia/features/multimedia/domain/failures/multimedia_failure.dart';
import 'package:tienda_al_dia/features/multimedia/domain/repositories/image_repository.dart';

class CaptureProductImage {
  const CaptureProductImage(this._repository);

  final ImageRepository _repository;

  Future<Either<MultimediaFailure, PickedImage?>> call() =>
      _repository.pick(ImageOrigin.camera);
}
