import 'package:fpdart/fpdart.dart';

extension EitherAccess<L, R> on Either<L, R> {
  L? get failureOrNull => fold<L?>((failure) => failure, (_) => null);

  R? get valueOrNull => fold<R?>((_) => null, (value) => value);
}
