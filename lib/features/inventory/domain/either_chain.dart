import 'package:fpdart/fpdart.dart';

extension InventoryEitherChain<L, R> on Either<L, R> {
  Future<Either<L, T>> andThenAsync<T>(
    Future<Either<L, T>> Function(R value) next,
  ) async => switch (this) {
    Left(:final value) => left<L, T>(value),
    Right(:final value) => await next(value),
  };
}

extension InventoryFutureEitherChain<L, R> on Future<Either<L, R>> {
  Future<Either<L, T>> andThen<T>(
    Future<Either<L, T>> Function(R value) next,
  ) async => (await this).andThenAsync(next);
}
