import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Generates and securely stores a 256-bit key in OS Keychain/Keystore
/// so the Drift SQLCipher database is encrypted at rest.
class EncryptionKeyManager {
  static const _storageKey = 'expense_manager_sqlcipher_key_v1';
  final FlutterSecureStorage _secureStorage;

  EncryptionKeyManager({FlutterSecureStorage? secureStorage})
    : _secureStorage =
          secureStorage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(encryptedSharedPreferences: true),
          );

  Future<String> getOrCreateDatabaseKey() async {
    final existingKey = await _secureStorage.read(key: _storageKey);
    if (existingKey != null && existingKey.isNotEmpty) {
      return existingKey;
    }

    final random = Random.secure();
    final keyBytes = List<int>.generate(32, (_) => random.nextInt(256));
    final encodedKey = base64UrlEncode(keyBytes);

    await _secureStorage.write(key: _storageKey, value: encodedKey);
    return encodedKey;
  }
}
