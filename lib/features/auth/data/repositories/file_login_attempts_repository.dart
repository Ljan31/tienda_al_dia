import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:tienda_al_dia/features/auth/domain/entities/login_attempts.dart';
import 'package:tienda_al_dia/features/auth/domain/repositories/login_attempts_repository.dart';

class FileLoginAttemptsRepository implements LoginAttemptsRepository {
  FileLoginAttemptsRepository({
    Future<Directory> Function() directory = getApplicationSupportDirectory,
  }) : _directory = directory;

  static const _fileName = 'login_attempts.json';

  final Future<Directory> Function() _directory;

  @override
  Future<LoginAttempts> read(String userId) async {
    final entry = (await _readAll())[userId];
    if (entry is! Map<String, dynamic>) return LoginAttempts.none;

    final failed = entry['failed'];
    final lockedUntil = entry['lockedUntil'];
    return LoginAttempts(
      failedCount: failed is int ? failed : 0,
      lockedUntil: lockedUntil is String ? DateTime.tryParse(lockedUntil) : null,
    );
  }

  @override
  Future<void> write(String userId, LoginAttempts attempts) async {
    final all = await _readAll();
    all[userId] = {
      'failed': attempts.failedCount,
      'lockedUntil': attempts.lockedUntil?.toUtc().toIso8601String(),
    };
    await _writeAll(all);
  }

  @override
  Future<void> clear(String userId) async {
    final all = await _readAll();
    if (all.remove(userId) != null) await _writeAll(all);
  }

  Future<File> _file() async =>
      File(p.join((await _directory()).path, _fileName));

  Future<Map<String, dynamic>> _readAll() async {
    try {
      final file = await _file();
      if (!file.existsSync()) return <String, dynamic>{};
      final decoded = jsonDecode(await file.readAsString());
      return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } on Exception {
      return <String, dynamic>{};
    }
  }

  Future<void> _writeAll(Map<String, dynamic> data) async {
    try {
      final file = await _file();
      await file.writeAsString(jsonEncode(data), flush: true);
    } on Exception {
      return;
    }
  }
}
