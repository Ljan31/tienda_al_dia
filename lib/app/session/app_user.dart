import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_user.freezed.dart';

enum AppRole { owner, cashier }

@freezed
abstract class AppUser with _$AppUser {
  const factory AppUser({required String name, required AppRole role}) =
      _AppUser;

  const AppUser._();

  bool get isOwner => role == AppRole.owner;

  String get roleLabel => isOwner ? 'Propietario' : 'Cajero';
}
