import 'package:freezed_annotation/freezed_annotation.dart';

part 'picked_image.freezed.dart';

@freezed
abstract class PickedImage with _$PickedImage {
  const factory PickedImage({
    required String path,
    required int sizeBytes,
  }) = _PickedImage;
}
