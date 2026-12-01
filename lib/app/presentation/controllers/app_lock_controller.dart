import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../core/security/app_lock_service.dart';

class AppLockController extends GetxController with WidgetsBindingObserver {
  final IAppLockService _lockService;

  final isLocked = false.obs;
  final isLockEnabled = false.obs;
  final isBiometricsEnabled = false.obs;
  final isBiometricsSupported = false.obs;
  final errorMessage = ''.obs;

  DateTime? _backgroundedAt;

  AppLockController(this._lockService);

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _initLockState();
  }

  Future<void> _initLockState() async {
    isLockEnabled.value = await _lockService.isAppLockEnabled();
    isBiometricsEnabled.value = await _lockService.isBiometricsEnabled();
    isBiometricsSupported.value = await _lockService.canCheckBiometrics();

    if (isLockEnabled.value) {
      isLocked.value = true;
      if (isBiometricsEnabled.value) {
        await tryBiometricUnlock();
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!isLockEnabled.value) return;

    if (state == AppLifecycleState.paused) {
      _backgroundedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed && _backgroundedAt != null) {
      final awaySeconds = DateTime.now().difference(_backgroundedAt!).inSeconds;
      _backgroundedAt = null;
      // Re-lock if app was backgrounded for > 5 seconds (ignores OS biometric prompt)
      if (awaySeconds > 5 && !isLocked.value) {
        isLocked.value = true;
        if (isBiometricsEnabled.value) {
          tryBiometricUnlock();
        }
      }
    }
  }

  Future<bool> submitPin(String pin) async {
    errorMessage.value = '';
    final valid = await _lockService.verifyPin(pin);
    if (valid) {
      isLocked.value = false;
      return true;
    } else {
      errorMessage.value = 'Incorrect PIN. Please try again.';
      return false;
    }
  }

  Future<void> tryBiometricUnlock() async {
    errorMessage.value = '';
    final authenticated = await _lockService.authenticateWithBiometrics();
    if (authenticated) {
      isLocked.value = false;
    }
  }

  Future<void> setupPin(String newPin) async {
    await _lockService.enablePinLock(newPin);
    isLockEnabled.value = true;
    isLocked.value = false;
  }

  Future<void> removeLock() async {
    await _lockService.disableAppLock();
    isLockEnabled.value = false;
    isBiometricsEnabled.value = false;
    isLocked.value = false;
  }

  Future<void> toggleBiometrics(bool enabled) async {
    if (enabled) {
      final ok = await _lockService.authenticateWithBiometrics();
      if (!ok) return;
    }
    await _lockService.setBiometricsEnabled(enabled);
    isBiometricsEnabled.value = enabled;
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }
}
