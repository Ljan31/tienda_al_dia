import 'package:tienda_al_dia/features/auth/domain/failures/auth_failure.dart';

abstract final class CredentialValidator {
  static const minPinLength = 4;
  static const maxPinLength = 8;
  static const maxNameLength = 80;

  static final _digitsOnly = RegExp(r'^\d+$');

  static ValidationFailure? name(String name) {
    final value = name.trim();
    if (value.isEmpty) {
      return const ValidationFailure(
        AuthField.name,
        'El nombre es obligatorio.',
      );
    }
    if (value.length > maxNameLength) {
      return const ValidationFailure(
        AuthField.name,
        'El nombre no puede superar $maxNameLength caracteres.',
      );
    }
    return null;
  }

  static ValidationFailure? pin(String pin, String confirmation) {
    if (pin.isEmpty) {
      return const ValidationFailure(AuthField.pin, 'El PIN es obligatorio.');
    }
    if (!_digitsOnly.hasMatch(pin)) {
      return const ValidationFailure(
        AuthField.pin,
        'El PIN solo puede contener números.',
      );
    }
    if (pin.length < minPinLength) {
      return const ValidationFailure(
        AuthField.pin,
        'El PIN debe tener al menos $minPinLength dígitos.',
      );
    }
    if (pin.length > maxPinLength) {
      return const ValidationFailure(
        AuthField.pin,
        'El PIN no puede superar $maxPinLength dígitos.',
      );
    }
    if (confirmation.isEmpty) {
      return const ValidationFailure(
        AuthField.pinConfirmation,
        'Confirma el PIN.',
      );
    }
    if (pin != confirmation) {
      return const ValidationFailure(
        AuthField.pinConfirmation,
        'Los PIN no coinciden.',
      );
    }
    return null;
  }
}
