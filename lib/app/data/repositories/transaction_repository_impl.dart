import 'package:expense_manager/app/core/utils/app_logger.dart';
import 'package:expense_manager/app/core/utils/enums.dart';
import 'package:get/get.dart';

import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/i_sync_repository.dart';
import '../../domain/repositories/i_transaction_repository.dart';
import '../datasources/local/app_database.dart';
import '../models/transaction_mapper.dart';

class TransactionRepositoryImpl implements ITransactionRepository {
  final AppDatabase _localDb;
  final ISyncRepository _syncRepository;
  final String Function() _currentUserIdProvider;

  TransactionRepositoryImpl({
    required AppDatabase localDb,
    required ISyncRepository syncRepository,
    required String Function() currentUserIdProvider,
  }) : _localDb = localDb,
       _syncRepository = syncRepository,
       _currentUserIdProvider = currentUserIdProvider;

  @override
  Future<List<TransactionEntity>> getTransactionsPaginated({
    required int limit,
    required int offset,
    TransactionFilter? filter,
  }) async {
    final rows = await _localDb.queryTransactionsPaginated(
      userId: _currentUserIdProvider(),
      limit: limit,
      offset: offset,
      filter: filter,
    );
    return rows.map(TransactionMapper.fromDrift).toList();
  }

  @override
  Stream<List<TransactionEntity>> watchRecentTransactions({int limit = 10}) {
    return _localDb
        .watchRecentTransactions(userId: _currentUserIdProvider(), limit: limit)
        .map((rows) => rows.map(TransactionMapper.fromDrift).toList());
  }

  @override
  Future<TransactionEntity?> getTransactionById(String id) async {
    final row = await _localDb.getTransactionById(id);
    return row != null ? TransactionMapper.fromDrift(row) : null;
  }

  @override
  Future<void> addTransaction(TransactionEntity transaction) async {
    return Get.find<IAppLogger>().traceAsync(
      'DB_ADD_TRANSACTION',
      layer: LogLayer.localDb,
      attributes: {
        'txId': transaction.sync.id,
        'type': transaction.type.name,
        'amount': transaction.amount,
      },
      action: (_) async {
        final now = DateTime.now().toUtc();
        final initialFieldTimes = {
          for (final key in transaction.toMergeableMap().keys) key: now,
        };

        final localReady = transaction.copyWith(
          sync: transaction.sync.copyWith(
            createdAt: now,
            updatedAt: now,
            fieldTimestamps: initialFieldTimes,
            syncStatus: SyncStatus.pendingCreate,
          ),
        );

        // 1. Write immediately to encrypted local DB
        await _localDb.upsertTransaction(
          TransactionMapper.toDriftCompanion(localReady),
        );

        // 2. Fire-and-forget background sync (never blocks UI when offline)
        _syncRepository.triggerFullSync();
      },
    );
  }

  @override
  Future<void> updateTransaction(TransactionEntity updated) async {
    final existing = await getTransactionById(updated.sync.id);
    final now = DateTime.now().toUtc();

    // Compute per-field timestamps ONLY for fields that actually changed!
    final updatedFieldTimes = Map<String, DateTime>.from(
      existing?.sync.fieldTimestamps ?? updated.sync.fieldTimestamps,
    );

    if (existing != null) {
      final oldMap = existing.toMergeableMap();
      final newMap = updated.toMergeableMap();
      for (final key in newMap.keys) {
        if (oldMap[key] != newMap[key]) {
          updatedFieldTimes[key] = now;
        }
      }
    }

    final nextStatus = existing?.sync.syncStatus == SyncStatus.pendingCreate
        ? SyncStatus.pendingCreate
        : SyncStatus.pendingUpdate;

    final localReady = updated.copyWith(
      sync: updated.sync.copyWith(
        updatedAt: now,
        fieldTimestamps: updatedFieldTimes,
        syncStatus: nextStatus,
      ),
    );

    await _localDb.upsertTransaction(
      TransactionMapper.toDriftCompanion(localReady),
    );
    _syncRepository.triggerFullSync();
  }

  @override
  Future<void> softDeleteTransaction(String id) async {
    final existing = await getTransactionById(id);
    if (existing == null) return;

    // Never synced to cloud -> safe to hard delete immediately
    if (existing.sync.syncStatus == SyncStatus.pendingCreate) {
      await _localDb.hardDeleteTransaction(id);
      return;
    }

    // Already synced -> soft delete so cloud learns about deletion
    final now = DateTime.now().toUtc();
    final softDeleted = existing.copyWith(
      sync: existing.sync.copyWith(
        updatedAt: now,
        deletedAt: now,
        syncStatus: SyncStatus.pendingDelete,
      ),
    );

    await _localDb.upsertTransaction(
      TransactionMapper.toDriftCompanion(softDeleted),
    );
    _syncRepository.triggerFullSync();
  }

  @override
  Future<void> restoreTransaction(String id) async {
    final existing = await getTransactionById(id);
    if (existing == null) return;

    final restored = existing.copyWith(
      sync: existing.sync.copyWith(
        updatedAt: DateTime.now().toUtc(),
        clearDeletedAt: true,
        syncStatus: SyncStatus.pendingUpdate,
      ),
    );

    await _localDb.upsertTransaction(
      TransactionMapper.toDriftCompanion(restored),
    );
    _syncRepository.triggerFullSync();
  }
}
