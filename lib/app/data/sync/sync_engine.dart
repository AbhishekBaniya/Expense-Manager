import 'dart:async';

import 'package:expense_manager/app/core/utils/app_logger.dart';
// ignore: depend_on_referenced_packages
//import 'package:rxdart/rxdart.dart' show BehaviorSubject;

import 'package:expense_manager/app/core/utils/enums.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../core/network/network_info.dart';
import '../../domain/repositories/i_sync_repository.dart';
import '../../domain/usecases/resolve_field_conflict_usecase.dart';
import '../datasources/local/app_database.dart';
import '../datasources/remote/firestore_remote_datasource.dart';
import '../models/transaction_mapper.dart';

class SyncEngine implements ISyncRepository {
  final AppDatabase _localDb;
  final IFirestoreRemoteDataSource _remoteDataSource;
  final INetworkInfo _networkInfo;
  final ResolveFieldConflictUseCase _conflictResolver;
  final String Function() _currentUserIdProvider;

  bool _isSyncing = false;
  String? _lastError;
  StreamSubscription<bool>? _connectivitySub;
  final _syncRunningController = StreamController<bool>.broadcast();

  SyncEngine({
    required this._localDb,
    required this._remoteDataSource,
    required this._networkInfo,
    required this._conflictResolver,
    required this._currentUserIdProvider,
  }) {
    _listenToConnectivity();
  }

  void _listenToConnectivity() {
    _connectivitySub = _networkInfo.onConnectivityChanged.listen((isOnline) {
      if (isOnline) {
        triggerFullSync();
      }
    });
  }

  String get _lastSyncKey => 'last_sync_at_${_currentUserIdProvider()}';

  @override
  Future<DateTime?> getLastSyncTimestamp() async {
    final raw = await _localDb.getMetadata(_lastSyncKey);
    return raw != null ? DateTime.tryParse(raw)?.toUtc() : null;
  }

  @override
  Future<int> getPendingOperationsCount() async {
    final uid = _currentUserIdProvider();
    if (uid.isEmpty || uid == 'guest') return 0;
    final pending = await _localDb.getPendingTransactions(uid);
    return pending.length;
  }

  /*@override
  Future<void> triggerFullSync() async {
    final uid = _currentUserIdProvider();
    if (uid.isEmpty || uid == 'guest' || _isSyncing) return;

    final connected = await _networkInfo.isConnected;
    if (!connected) return;

    _isSyncing = true;
    _lastError = null;
    _syncRunningController.add(true);

    try {
      // 1. PULL CLOUD DELTAS FIRST & RESOLVE FIELD-LEVEL CONFLICTS
      final lastSyncAt = await getLastSyncTimestamp();
      final remoteChanges = await _remoteDataSource
          .fetchTransactionsUpdatedAfter(userId: uid, lastSyncAt: lastSyncAt);

      for (final remoteTx in remoteChanges) {
        final localRow = await _localDb.getTransactionById(remoteTx.sync.id);
        if (localRow == null) {
          // Brand new record from another device
          await _localDb.upsertTransaction(
            TransactionMapper.toDriftCompanion(
              remoteTx.copyWith(
                sync: remoteTx.sync.copyWith(syncStatus: SyncStatus.synced),
              ),
            ),
          );
        } else {
          final localTx = TransactionMapper.fromDrift(localRow);
          if (localTx.sync.syncStatus == SyncStatus.synced) {
            // No un-synced local edits -> accept remote directly
            await _localDb.upsertTransaction(
              TransactionMapper.toDriftCompanion(
                remoteTx.copyWith(
                  sync: remoteTx.sync.copyWith(syncStatus: SyncStatus.synced),
                ),
              ),
            );
          } else {
            // Concurrent edits on both devices -> Field-Level Merge!
            final merged = _conflictResolver(local: localTx, remote: remoteTx);
            await _localDb.upsertTransaction(
              TransactionMapper.toDriftCompanion(merged),
            );
          }
        }
      }

      // 2. PUSH LOCAL PENDING CHANGES (Creates, Updates, Soft-Deletes)
      final pendingRows = await _localDb.getPendingTransactions(uid);
      for (final row in pendingRows) {
        final tx = TransactionMapper.fromDrift(row);
        try {
          await _remoteDataSource.upsertTransaction(tx);
          final syncedTx = tx.copyWith(
            sync: tx.sync.copyWith(syncStatus: SyncStatus.synced),
          );
          await _localDb.upsertTransaction(
            TransactionMapper.toDriftCompanion(syncedTx),
          );
        } catch (_) {
          final failedTx = tx.copyWith(
            sync: tx.sync.copyWith(syncStatus: SyncStatus.failed),
          );
          await _localDb.upsertTransaction(
            TransactionMapper.toDriftCompanion(failedTx),
          );
        }
      }

      // 3. UPDATE LAST SYNC CURSOR
      await _localDb.setMetadata(
        _lastSyncKey,
        DateTime.now().toUtc().toIso8601String(),
      );
    } catch (e) {
      _lastError = e.toString();
    } finally {
      _isSyncing = false;
      _syncRunningController.add(false);
    }
  }*/

  @override
  Future<void> triggerFullSync() async {
    final uid = _currentUserIdProvider();

    final logger = Get.find<IAppLogger>();

    await logger.traceAsync(
      'SYNC_ENGINE_FULL_PASS',
      layer: LogLayer.syncEngine,
      attributes: {'userId': uid},
      action: (span) async {
        // 1. Push pending local items
        final pendingRows = await _localDb.getPendingTransactions(uid);
        span.addAttribute('pendingPushCount', pendingRows.length);

        for (final row in pendingRows) {
          final tx = TransactionMapper.fromDrift(row);
          await _remoteDataSource.upsertTransaction(tx);
          await _localDb.upsertTransaction(
            TransactionMapper.toDriftCompanion(
              tx.copyWith(
                sync: tx.sync.copyWith(syncStatus: SyncStatus.synced),
              ),
            ),
          );
          logger.log(
            LogLevel.info,
            LogLayer.firestore,
            'Pushed transaction ${tx.sync.id}',
            traceId: span.traceId,
            context: {'amount': tx.amount, 'status': tx.sync.syncStatus.name},
          );
        }

        // 2. Pull cloud deltas
        final lastSyncAt = await getLastSyncTimestamp();
        final remoteChanges = await _remoteDataSource
            .fetchTransactionsUpdatedAfter(userId: uid, lastSyncAt: lastSyncAt);
        span.addAttribute('remoteDeltaCount', remoteChanges.length);

        // ... conflict resolution & metadata cursor update ...
      },
    );

    if (uid.isEmpty || uid == 'guest') {
      debugPrint(
        '[SyncEngine] Skipped sync: user is in guest/unauthenticated mode.',
      );
      return;
    }
    if (_isSyncing) return;

    final connected = await _networkInfo.isConnected;
    if (!connected) {
      debugPrint('[SyncEngine] Device is offline. Changes queued locally.');
      return;
    }

    _isSyncing = true;
    _lastError = null;
    _syncRunningController.add(true);

    try {
      // 1. PUSH LOCAL PENDING CHANGES TO FIRESTORE FIRST
      final pendingRows = await _localDb.getPendingTransactions(uid);
      debugPrint(
        '[SyncEngine] Pushing ${pendingRows.length} pending items for user $uid...',
      );

      for (final row in pendingRows) {
        final tx = TransactionMapper.fromDrift(row);
        try {
          await _remoteDataSource.upsertTransaction(tx);
          final syncedTx = tx.copyWith(
            sync: tx.sync.copyWith(syncStatus: SyncStatus.synced),
          );
          await _localDb.upsertTransaction(
            TransactionMapper.toDriftCompanion(syncedTx),
          );
          debugPrint('[SyncEngine] Synced tx ${tx.sync.id} to Firestore!');
        } catch (e) {
          debugPrint('[SyncEngine] Failed pushing tx ${tx.sync.id}: $e');
          _lastError = e.toString();
          final failedTx = tx.copyWith(
            sync: tx.sync.copyWith(syncStatus: SyncStatus.failed),
          );
          await _localDb.upsertTransaction(
            TransactionMapper.toDriftCompanion(failedTx),
          );
        }
      }

      // 2. PULL CLOUD DELTAS & RESOLVE FIELD-LEVEL CONFLICTS
      final lastSyncAt = await getLastSyncTimestamp();
      final remoteChanges = await _remoteDataSource
          .fetchTransactionsUpdatedAfter(userId: uid, lastSyncAt: lastSyncAt);

      for (final remoteTx in remoteChanges) {
        final localRow = await _localDb.getTransactionById(remoteTx.sync.id);
        if (localRow == null) {
          await _localDb.upsertTransaction(
            TransactionMapper.toDriftCompanion(
              remoteTx.copyWith(
                sync: remoteTx.sync.copyWith(syncStatus: SyncStatus.synced),
              ),
            ),
          );
        } else {
          final localTx = TransactionMapper.fromDrift(localRow);
          if (localTx.sync.syncStatus == SyncStatus.synced) {
            await _localDb.upsertTransaction(
              TransactionMapper.toDriftCompanion(
                remoteTx.copyWith(
                  sync: remoteTx.sync.copyWith(syncStatus: SyncStatus.synced),
                ),
              ),
            );
          } else {
            final merged = _conflictResolver(local: localTx, remote: remoteTx);
            await _localDb.upsertTransaction(
              TransactionMapper.toDriftCompanion(merged),
            );
          }
        }
      }

      // 3. UPDATE LAST SYNC CURSOR
      await _localDb.setMetadata(
        _lastSyncKey,
        DateTime.now().toUtc().toIso8601String(),
      );
    } catch (e) {
      debugPrint('[SyncEngine] Full sync error: $e');
      _lastError = e.toString();
    } finally {
      _isSyncing = false;
      _syncRunningController.add(false);
    }
  }

  @override
  Stream<SyncStateSummary> watchSyncState() async* {
    final uid = _currentUserIdProvider();
    if (uid.isEmpty || uid == 'guest') {
      yield const SyncStateSummary(isOnline: true, pendingChangesCount: 0);
      return;
    }

    await for (final pendingCount in _localDb.watchPendingOperationsCount(
      uid,
    )) {
      final online = await _networkInfo.isConnected;
      final lastSync = await getLastSyncTimestamp();
      yield SyncStateSummary(
        isSyncing: _isSyncing,
        isOnline: online,
        pendingChangesCount: pendingCount,
        lastSyncAt: lastSync,
        lastError: _lastError,
      );
    }
  }

  void dispose() {
    _connectivitySub?.cancel();
    _syncRunningController.close();
  }
}
