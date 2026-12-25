import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/multimedia/domain/entities/barcode_format_kind.dart';
import 'package:tienda_al_dia/features/multimedia/domain/failures/multimedia_failure.dart';
import 'package:tienda_al_dia/features/multimedia/domain/repositories/barcode_registry.dart';
import 'package:tienda_al_dia/features/multimedia/domain/services/barcode_validator.dart';

class ValidateBarcode {
  const ValidateBarcode(this._validator, this._registry);

  final BarcodeValidator _validator;
  final BarcodeRegistry _registry;

  Either<MultimediaFailure, String> format(
    String? raw, {
    BarcodeFormatKind format = BarcodeFormatKind.unknown,
  }) => _validator.validate(raw, format: format);

  /// Valida el formato y verifica que ningún otro producto use el código.
  /// [currentProductId] excluye al producto que se está editando.
  Future<Either<MultimediaFailure, String>> call(
    String? raw, {
    BarcodeFormatKind format = BarcodeFormatKind.unknown,
    String? currentProductId,
  }) async {
    final validated = _validator.validate(raw, format: format);
    final code = validated.toNullable();
    if (code == null) return validated;

    final lookup = await _registry.findProductIdByBarcode(code);
    return lookup.flatMap((ownerId) {
      if (ownerId != null && ownerId != currentProductId) {
        return left<MultimediaFailure, String>(DuplicateBarcodeFailure(ownerId));
      }
      return right<MultimediaFailure, String>(code);
    });
  }
}
