import 'package:fpdart/fpdart.dart';

extension EitherAccess<L, R> on Either<L, R> {
  L? get failureOrNull => switch (this) {
    Left(:final value) => value,
    Right() => null,
  };

  R? get valueOrNull => switch (this) {
    Left() => null,
    Right(:final value) => value,
  };

  Future<Either<L, T>> andThenAsync<T>(
    Future<Either<L, T>> Function(R value) next,
  ) async => switch (this) {
    Left(:final value) => left<L, T>(value),
    Right(:final value) => await next(value),
  };
}

extension FutureEitherChain<L, R> on Future<Either<L, R>> {
  Future<Either<L, T>> andThen<T>(
    Future<Either<L, T>> Function(R value) next,
  ) async => (await this).andThenAsync(next);
}
