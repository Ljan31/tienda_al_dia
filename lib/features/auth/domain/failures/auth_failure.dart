import 'package:tienda_al_dia/core/errors/failure.dart';

enum AuthField { name, pin, pinConfirmation }

sealed class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

final class ValidationFailure extends AuthFailure {
  const ValidationFailure(this.field, super.message);

  final AuthField field;
}

final class OwnerNotFoundFailure extends AuthFailure {
  const OwnerNotFoundFailure()
      : super('No se encontró la cuenta del propietario.');
}

final class OwnerAlreadyConfiguredFailure extends AuthFailure {
  const OwnerAlreadyConfiguredFailure()
      : super('El propietario ya fue configurado.');
}

final class UserNotFoundFailure extends AuthFailure {
  const UserNotFoundFailure() : super('El usuario no existe.');
}

final class UserInactiveFailure extends AuthFailure {
  const UserInactiveFailure() : super('Este usuario está desactivado.');
}

final class PinNotConfiguredFailure extends AuthFailure {
  const PinNotConfiguredFailure() : super('Este usuario aún no tiene PIN.');
}

final class InvalidPinFailure extends AuthFailure {
  InvalidPinFailure(this.remainingAttempts)
      : super(
          remainingAttempts == 1
              ? 'PIN incorrecto. Te queda 1 intento.'
              : 'PIN incorrecto. Te quedan $remainingAttempts intentos.',
        );

  final int remainingAttempts;
}

final class LockedOutFailure extends AuthFailure {
  LockedOutFailure(this.remaining)
      : super(
          'Demasiados intentos fallidos. '
          'Espera ${remaining.inSeconds} s.',
        );

  final Duration remaining;
}

final class PermissionDeniedFailure extends AuthFailure {
  const PermissionDeniedFailure()
      : super('No tienes permiso para realizar esta acción.');
}

final class NotAuthenticatedFailure extends AuthFailure {
  const NotAuthenticatedFailure() : super('Inicia sesión para continuar.');
}

final class CannotModifyOwnerFailure extends AuthFailure {
  const CannotModifyOwnerFailure()
      : super('No se puede modificar al propietario.');
}

final class DuplicateUserNameFailure extends AuthFailure {
  const DuplicateUserNameFailure()
      : super('Ya existe un usuario con ese nombre.');
}

final class StorageFailure extends AuthFailure {
  const StorageFailure()
      : super('No se pudo acceder a los datos del dispositivo.');
}
