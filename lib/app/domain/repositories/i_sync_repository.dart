class SyncStateSummary {
  final bool isSyncing;
  final bool isOnline;
  final int pendingChangesCount;
  final DateTime? lastSyncAt;
  final String? lastError;

  const SyncStateSummary({
    this.isSyncing = false,
    this.isOnline = true,
    this.pendingChangesCount = 0,
    this.lastSyncAt,
    this.lastError,
  });
}

abstract interface class ISyncRepository {
  Stream<SyncStateSummary> watchSyncState();
  Future<void> triggerFullSync();
  Future<int> getPendingOperationsCount();
  Future<DateTime?> getLastSyncTimestamp();
}
