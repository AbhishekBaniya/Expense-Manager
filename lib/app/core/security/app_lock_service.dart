import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

abstract interface class IAppLockService {
  Future<bool> isAppLockEnabled();
  Future<bool> isBiometricsEnabled();
  Future<bool> canCheckBiometrics();
  Future<void> enablePinLock(String pin);
  Future<void> disableAppLock();
  Future<void> setBiometricsEnabled(bool enabled);
  Future<bool> verifyPin(String pin);
  Future<bool> authenticateWithBiometrics();
}

class AppLockServiceImpl implements IAppLockService {
  static const _keyLockEnabled = 'app_lock_enabled_v1';
  static const _keyPinHash = 'app_lock_pin_hash_v1';
  static const _keyPinSalt = 'app_lock_pin_salt_v1';
  static const _keyBioEnabled = 'app_lock_bio_enabled_v1';

  final FlutterSecureStorage _storage;
  final LocalAuthentication _localAuth;

  AppLockServiceImpl({
    FlutterSecureStorage? storage,
    LocalAuthentication? localAuth,
  }) : _storage =
           storage ??
           const FlutterSecureStorage(
             aOptions: AndroidOptions(encryptedSharedPreferences: true),
           ),
       _localAuth = localAuth ?? LocalAuthentication();

  String _hashPin(String pin, String salt) {
    final bytes = utf8.encode('$salt:$pin');
    return sha256.convert(bytes).toString();
  }

  String _generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  @override
  Future<bool> isAppLockEnabled() async {
    return (await _storage.read(key: _keyLockEnabled)) == 'true';
  }

  @override
  Future<bool> isBiometricsEnabled() async {
    return (await _storage.read(key: _keyBioEnabled)) == 'true';
  }

  @override
  Future<bool> canCheckBiometrics() async {
    try {
      final isSupported = await _localAuth.isDeviceSupported();
      final canCheck = await _localAuth.canCheckBiometrics;
      return isSupported && canCheck;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<void> enablePinLock(String pin) async {
    final salt = _generateSalt();
    final hash = _hashPin(pin, salt);
    await _storage.write(key: _keyPinSalt, value: salt);
    await _storage.write(key: _keyPinHash, value: hash);
    await _storage.write(key: _keyLockEnabled, value: 'true');
  }

  @override
  Future<void> disableAppLock() async {
    await _storage.delete(key: _keyPinSalt);
    await _storage.delete(key: _keyPinHash);
    await _storage.write(key: _keyLockEnabled, value: 'false');
    await _storage.write(key: _keyBioEnabled, value: 'false');
  }

  @override
  Future<void> setBiometricsEnabled(bool enabled) async {
    await _storage.write(key: _keyBioEnabled, value: enabled.toString());
  }

  @override
  Future<bool> verifyPin(String pin) async {
    final salt = await _storage.read(key: _keyPinSalt);
    final storedHash = await _storage.read(key: _keyPinHash);
    if (salt == null || storedHash == null) return false;
    return _hashPin(pin, salt) == storedHash;
  }

  @override
  Future<bool> authenticateWithBiometrics() async {
    try {
      final available = await canCheckBiometrics();
      if (!available) return false;

      return await _localAuth.authenticate(
        localizedReason: 'Authenticate to unlock Expense Manager',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
    } on PlatformException {
      return false;
    }
  }
}
