import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../config/app_config.dart';

/// Provides salted SHA-256 password hashing, constant-time hash verification,
/// and deterministic 6-digit mock OTP generation for offline authentication.
class SecurityHashService {
  static const String _rotaLocalSalt = 'ROTA_2026_OFFLINE_SALT_v1';

  /// Computes a salted lowercase 64-character SHA-256 hex digest for [plainPassword].
  String hashPassword({
    required String email,
    required String plainPassword,
  }) {
    final String normalizedEmail = email.trim().toLowerCase();
    final String payload = '$_rotaLocalSalt::$normalizedEmail::$plainPassword';
    final List<int> bytes = utf8.encode(payload);
    return sha256.convert(bytes).toString();
  }

  /// Verifies [plainPassword] against [storedHash] using constant-time comparison.
  bool verifyPassword({
    required String email,
    required String plainPassword,
    required String storedHash,
  }) {
    final String computedHash = hashPassword(
      email: email,
      plainPassword: plainPassword,
    );
    return _constantTimeEquals(computedHash, storedHash);
  }

  /// Returns the deterministic 6-digit mock OTP code configured for offline recovery.
  String generateMockSixDigitOtp() {
    return AppConfig.defaultMockotpCode;
  }

  bool _constantTimeEquals(String a, String b) {
    final List<int> bytesA = utf8.encode(a);
    final List<int> bytesB = utf8.encode(b);
    if (bytesA.length != bytesB.length) {
      return false;
    }
    int diff = 0;
    for (int i = 0; i < bytesA.length; i++) {
      diff |= bytesA[i] ^ bytesB[i];
    }
    return diff == 0;
  }
}
