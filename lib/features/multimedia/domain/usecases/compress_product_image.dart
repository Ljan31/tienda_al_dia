import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/multimedia/domain/either_chain.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/compressed_image.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/picked_image.dart';
import 'package:tienda_al_dia/features/multimedia/domain/failures/multimedia_failure.dart';
import 'package:tienda_al_dia/features/multimedia/domain/repositories/image_repository.dart';
import 'package:tienda_al_dia/features/multimedia/domain/services/image_validator.dart';

class CompressProductImage {
  const CompressProductImage(this._repository, this._validator);

  final ImageRepository _repository;
  final ImageValidator _validator;

  Future<Either<MultimediaFailure, CompressedImage>> call(PickedImage image) =>
      _validator.validate(image).andThenAsync(_repository.compress);
}
