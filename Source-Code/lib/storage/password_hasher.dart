import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Hashes and verifies passwords using PBKDF2-HMAC-SHA256 with a random salt.
///
/// Encoded format: `pbkdf2_sha256$<iterations>$<saltBase64>$<hashBase64>`
abstract final class PasswordHasher {
  static const String _algorithm = 'pbkdf2_sha256';
  static const int _defaultIterations = 10000;
  static const int _saltLengthBytes = 16;
  static const int _derivedKeyLengthBytes = 32;

  static String hash(String password, {int iterations = _defaultIterations}) {
    final random = Random.secure();
    final salt = Uint8List.fromList(
      List<int>.generate(_saltLengthBytes, (_) => random.nextInt(256)),
    );
    final derivedKey = _pbkdf2Sha256(
      utf8.encode(password),
      salt,
      iterations,
      _derivedKeyLengthBytes,
    );

    return [
      _algorithm,
      iterations.toString(),
      base64UrlEncode(salt),
      base64UrlEncode(derivedKey),
    ].join(r'$');
  }

  static bool verify(String password, String storedHash) {
    final parts = storedHash.split(r'$');
    if (parts.length != 4 || parts[0] != _algorithm) {
      return false;
    }

    final iterations = int.tryParse(parts[1]);
    if (iterations == null || iterations <= 0) {
      return false;
    }

    try {
      final salt = base64Url.decode(parts[2]);
      final expectedKey = base64Url.decode(parts[3]);
      final actualKey = _pbkdf2Sha256(
        utf8.encode(password),
        salt,
        iterations,
        expectedKey.length,
      );
      return _constantTimeEquals(actualKey, expectedKey);
    } on FormatException {
      return false;
    }
  }

  static Uint8List _pbkdf2Sha256(
    List<int> password,
    List<int> salt,
    int iterations,
    int dkLen,
  ) {
    final hmac = Hmac(sha256, password);
    const hashLen = 32;
    final blockCount = (dkLen / hashLen).ceil();
    final result = BytesBuilder(copy: false);

    for (var blockIndex = 1; blockIndex <= blockCount; blockIndex++) {
      final blockBytes = Uint8List(4)
        ..[0] = (blockIndex >> 24) & 0xff
        ..[1] = (blockIndex >> 16) & 0xff
        ..[2] = (blockIndex >> 8) & 0xff
        ..[3] = blockIndex & 0xff;

      var u = hmac.convert([...salt, ...blockBytes]).bytes;
      final t = Uint8List.fromList(u);

      for (var i = 1; i < iterations; i++) {
        u = hmac.convert(u).bytes;
        for (var j = 0; j < hashLen; j++) {
          t[j] ^= u[j];
        }
      }

      result.add(t);
    }

    return Uint8List.sublistView(result.toBytes(), 0, dkLen);
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
