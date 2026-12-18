import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:tienda_al_dia/features/auth/domain/services/pin_hasher.dart';

typedef _ParsedHash = ({int iterations, Uint8List salt, Uint8List hash});

class Pbkdf2PinHasher implements PinHasher {
  const Pbkdf2PinHasher({this.iterations = defaultIterations});

  static const defaultIterations = 100000;

  static const _algorithm = 'pbkdf2-sha256';
  static const _saltLength = 16;
  static const _maxStoredIterations = 2000000;

  final int iterations;

  @override
  Future<String> hash(String pin) {
    final salt = _randomBytes(_saltLength);
    final rounds = iterations;
    return Isolate.run(() {
      final derived = _derive(pin, salt, rounds);
      return '$_algorithm\$$rounds\$${base64.encode(salt)}'
          '\$${base64.encode(derived)}';
    });
  }

  @override
  Future<bool> verify({
    required String pin,
    required String storedHash,
  }) async {
    final parsed = _parse(storedHash);
    if (parsed == null) return false;
    final derived = await Isolate.run(
      () => _derive(pin, parsed.salt, parsed.iterations),
    );
    return _constantTimeEquals(derived, parsed.hash);
  }

  static _ParsedHash? _parse(String stored) {
    final parts = stored.split(r'$');
    if (parts.length != 4 || parts[0] != _algorithm) return null;
    final rounds = int.tryParse(parts[1]);
    if (rounds == null || rounds < 1 || rounds > _maxStoredIterations) {
      return null;
    }
    try {
      return (
        iterations: rounds,
        salt: base64.decode(parts[2]),
        hash: base64.decode(parts[3]),
      );
    } on FormatException {
      return null;
    }
  }

  static Uint8List _derive(String pin, Uint8List salt, int rounds) {
    final hmac = Hmac(sha256, utf8.encode(pin));
    var block = hmac.convert([...salt, 0, 0, 0, 1]).bytes;
    final result = Uint8List.fromList(block);
    for (var i = 1; i < rounds; i++) {
      block = hmac.convert(block).bytes;
      for (var j = 0; j < result.length; j++) {
        result[j] ^= block[j];
      }
    }
    return result;
  }

  static Uint8List _randomBytes(int length) {
    final random = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(length, (_) => random.nextInt(256)),
    );
  }

  static bool _constantTimeEquals(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
