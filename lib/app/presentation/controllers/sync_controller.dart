import 'dart:async';

import 'package:get/get.dart';

import '../../domain/repositories/i_sync_repository.dart';

class SyncController extends GetxController {
  final ISyncRepository _syncRepository;
  StreamSubscription<SyncStateSummary>? _sub;

  final syncState = const SyncStateSummary().obs;

  SyncController(this._syncRepository);

  @override
  void onInit() {
    super.onInit();
    _sub = _syncRepository.watchSyncState().listen((state) {
      syncState.value = state;
    });
    // Kick off non-blocking background sync immediately on app launch
    _syncRepository.triggerFullSync();
  }

  Future<void> syncNow() => _syncRepository.triggerFullSync();

  String get statusLabel {
    final s = syncState.value;
    if (s.isSyncing) return '↻ Syncing...';
    if (!s.isOnline) {
      return s.pendingChangesCount > 0
          ? 'Offline • ${s.pendingChangesCount} changes will sync later'
          : 'Offline';
    }
    if (s.lastError != null) return '⚠ Sync failed';
    if (s.pendingChangesCount > 0) {
      return '⏳ ${s.pendingChangesCount} changes waiting';
    }
    return '✓ Synced';
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
