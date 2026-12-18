import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/auth_user.dart';
import 'package:tienda_al_dia/features/auth/domain/failures/auth_failure.dart';
import 'package:tienda_al_dia/features/auth/domain/repositories/auth_repository.dart';
import 'package:tienda_al_dia/features/auth/domain/services/credential_validator.dart';
import 'package:tienda_al_dia/features/auth/domain/services/pin_hasher.dart';
import 'package:tienda_al_dia/features/auth/domain/utils/either_extensions.dart';

class SetupOwnerUseCase {
  const SetupOwnerUseCase(this._repository, this._hasher);

  final AuthRepository _repository;
  final PinHasher _hasher;

  Future<Either<AuthFailure, AuthUser>> call({
    required String name,
    required String pin,
    required String pinConfirmation,
  }) async {
    final cleanName = name.trim();
    final invalid = CredentialValidator.name(cleanName) ??
        CredentialValidator.pin(pin, pinConfirmation);
    if (invalid != null) return left(invalid);

    final ownerResult = await _repository.getOwner();
    final failure = ownerResult.failureOrNull;
    if (failure != null) return left(failure);

    final owner = ownerResult.valueOrNull!;
    if (owner.hasPin) return left(const OwnerAlreadyConfiguredFailure());

    final pinHash = await _hasher.hash(pin);
    return _repository.configureOwner(
      ownerId: owner.id,
      name: cleanName,
      pinHash: pinHash,
    );
  }
}
