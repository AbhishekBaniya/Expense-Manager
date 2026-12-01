import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:get/get.dart';

import 'dashboard_controller.dart';
import 'sync_controller.dart';
import 'transaction_controller.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth;
  StreamSubscription<User?>? _authSub;

  final currentUser = Rxn<User>();
  final isGuestMode = false.obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  AuthController({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  bool get isAuthenticated => currentUser.value != null || isGuestMode.value;
  String get activeUserId => currentUser.value?.uid ?? 'guest';

  @override
  void onInit() {
    super.onInit();
    currentUser.value = _auth.currentUser;
    if (currentUser.value != null) {
      FirebaseCrashlytics.instance.setUserIdentifier(currentUser.value!.uid);
    }
    _authSub = _auth.authStateChanges().listen((user) {
      currentUser.value = user;
      if (user != null) {
        isGuestMode.value = false;
        FirebaseCrashlytics.instance.setUserIdentifier(user.uid);
        _refreshAppDataAndSync();
      }
    });
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      errorMessage.value = _mapFirebaseError(e.code);
    } catch (e) {
      errorMessage.value = 'Sign in failed. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> registerWithEmail({
    required String email,
    required String password,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      errorMessage.value = _mapFirebaseError(e.code);
    } catch (e) {
      errorMessage.value = 'Registration failed. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  void continueAsGuest() {
    isGuestMode.value = true;
    errorMessage.value = '';
    FirebaseCrashlytics.instance.setUserIdentifier('guest');
    _refreshLocalOnlyData();
  }

  Future<void> logout() async {
    await _auth.signOut();
    isGuestMode.value = false;
    currentUser.value = null;
    FirebaseCrashlytics.instance.setUserIdentifier('');
  }

  Future<void> _refreshAppDataAndSync() async {
    if (Get.isRegistered<TransactionController>()) {
      await Get.find<TransactionController>().refreshList();
    }
    if (Get.isRegistered<DashboardController>()) {
      await Get.find<DashboardController>().recalculateDashboardMetrics();
    }
    if (Get.isRegistered<SyncController>()) {
      await Get.find<SyncController>().syncNow();
    }
  }

  Future<void> _refreshLocalOnlyData() async {
    if (Get.isRegistered<TransactionController>()) {
      await Get.find<TransactionController>().refreshList();
    }
    if (Get.isRegistered<DashboardController>()) {
      await Get.find<DashboardController>().recalculateDashboardMetrics();
    }
  }

  String _mapFirebaseError(String code) {
    return switch (code) {
      'user-not-found' => 'No account found for that email.',
      'wrong-password' ||
      'invalid-credential' => 'Incorrect email or password.',
      'email-already-in-use' => 'An account already exists with that email.',
      'weak-password' => 'Password must be at least 6 characters.',
      'invalid-email' => 'Please enter a valid email address.',
      'network-request-failed' =>
        'No internet. Use Guest Mode for offline access.',
      _ => 'Authentication error ($code).',
    };
  }

  @override
  void onClose() {
    _authSub?.cancel();
    super.onClose();
  }
}
