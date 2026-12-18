import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/setup_status.dart';
import 'package:tienda_al_dia/features/auth/domain/failures/auth_failure.dart';
import 'package:tienda_al_dia/features/auth/domain/repositories/auth_repository.dart';

class GetSetupStatusUseCase {
  const GetSetupStatusUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<AuthFailure, SetupStatus>> call() async {
    final result = await _repository.getOwner();
    return result.fold<Either<AuthFailure, SetupStatus>>(
      (failure) => failure is OwnerNotFoundFailure
          ? right(SetupStatus.ownerMissing)
          : left(failure),
      (owner) => right(
        owner.hasPin ? SetupStatus.ready : SetupStatus.ownerPending,
      ),
    );
  }
}
