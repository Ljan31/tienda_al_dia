import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:tienda_al_dia/core/database/app_database.dart';
import 'package:tienda_al_dia/features/auth/data/mappers/user_mapper.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/auth_user.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/user_credentials.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/user_role.dart';
import 'package:tienda_al_dia/features/auth/domain/failures/auth_failure.dart';
import 'package:tienda_al_dia/features/auth/domain/repositories/auth_repository.dart';

class DriftAuthRepository implements AuthRepository {
  const DriftAuthRepository(this._db);

  final AppDatabase _db;

  @override
  Future<Either<AuthFailure, AuthUser>> getOwner() {
    return _safely<AuthUser>(() async {
      final row =
          await (_db.select(_db.usersTable)
                ..where((u) => u.role.equals(UserRole.owner.name))
                ..orderBy([(u) => OrderingTerm.asc(u.createdAt)])
                ..limit(1))
              .getSingleOrNull();
      return row == null
          ? left(const OwnerNotFoundFailure())
          : right(row.toEntity());
    });
  }

  @override
  Future<Either<AuthFailure, List<AuthUser>>> getUsers({
    bool onlyActive = false,
  }) {
    return _safely<List<AuthUser>>(() async {
      final query = _db.select(_db.usersTable)
        ..orderBy([
          (u) => OrderingTerm.desc(u.role),
          (u) => OrderingTerm.asc(u.name),
        ]);
      if (onlyActive) query.where((u) => u.isActive.equals(true));
      final rows = await query.get();
      return right(rows.map((row) => row.toEntity()).toList());
    });
  }

  @override
  Future<Either<AuthFailure, AuthUser>> getUser(String userId) =>
      _safely<AuthUser>(() => _fetch(userId));

  @override
  Future<Either<AuthFailure, UserCredentials>> getCredentials(String userId) {
    return _safely<UserCredentials>(() async {
      final row = await _findRow(userId);
      return row == null
          ? left(const UserNotFoundFailure())
          : right(row.toCredentials());
    });
  }

  @override
  Future<Either<AuthFailure, bool>> isNameTaken(
    String name, {
    String? excludingUserId,
  }) {
    return _safely<bool>(() async {
      final rows = await _db.select(_db.usersTable).get();
      final target = name.trim().toLowerCase();
      final taken = rows.any(
        (row) =>
            row.id != excludingUserId &&
            row.name.trim().toLowerCase() == target,
      );
      return right(taken);
    });
  }

  @override
  Future<Either<AuthFailure, AuthUser>> configureOwner({
    required String ownerId,
    required String name,
    required String pinHash,
  }) {
    return _safely<AuthUser>(() async {
      final updated =
          await (_db.update(_db.usersTable)..where(
                (u) =>
                    u.id.equals(ownerId) &
                    u.role.equals(UserRole.owner.name) &
                    u.pinHash.isNull(),
              ))
              .write(
                UsersTableCompanion(
                  name: Value(name),
                  pinHash: Value(pinHash),
                  updatedAt: Value(DateTime.now()),
                  isSynced: const Value(false),
                ),
              );
      if (updated == 0) return left(const OwnerAlreadyConfiguredFailure());
      return _fetch(ownerId);
    });
  }

  @override
  Future<Either<AuthFailure, AuthUser>> createCashier({
    required String name,
    required String pinHash,
  }) {
    return _safely<AuthUser>(() async {
      final row = await _db
          .into(_db.usersTable)
          .insertReturning(
            UsersTableCompanion.insert(
              name: name,
              role: UserRole.cashier.name,
              pinHash: Value(pinHash),
            ),
          );
      return right(row.toEntity());
    });
  }

  @override
  Future<Either<AuthFailure, AuthUser>> renameUser({
    required String userId,
    required String name,
  }) => _update(userId, UsersTableCompanion(name: Value(name)));

  @override
  Future<Either<AuthFailure, AuthUser>> updatePinHash({
    required String userId,
    required String pinHash,
  }) => _update(userId, UsersTableCompanion(pinHash: Value(pinHash)));

  @override
  Future<Either<AuthFailure, AuthUser>> setActive({
    required String userId,
    required bool isActive,
  }) => _update(userId, UsersTableCompanion(isActive: Value(isActive)));

  Future<Either<AuthFailure, AuthUser>> _update(
    String userId,
    UsersTableCompanion changes,
  ) {
    return _safely<AuthUser>(() async {
      final updated =
          await (_db.update(
            _db.usersTable,
          )..where((u) => u.id.equals(userId))).write(
            changes.copyWith(
              updatedAt: Value(DateTime.now()),
              isSynced: const Value(false),
            ),
          );
      if (updated == 0) return left(const UserNotFoundFailure());
      return _fetch(userId);
    });
  }

  Future<UserRow?> _findRow(String userId) {
    return (_db.select(
      _db.usersTable,
    )..where((u) => u.id.equals(userId))).getSingleOrNull();
  }

  Future<Either<AuthFailure, AuthUser>> _fetch(String userId) async {
    final row = await _findRow(userId);
    return row == null
        ? left(const UserNotFoundFailure())
        : right(row.toEntity());
  }

  Future<Either<AuthFailure, T>> _safely<T>(
    Future<Either<AuthFailure, T>> Function() action,
  ) async {
    try {
      return await action();
    } on Exception {
      return left(const StorageFailure());
    }
  }
}
