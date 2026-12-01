import 'package:expense_manager/app/core/utils/enums.dart';

import '../entities/transaction_entity.dart';

/// Implements required Field-Level Conflict Resolution:
/// - Non-conflicting field edits across devices both survive.
/// - Conflicting edits to the SAME field resolve via Last-Write-Wins (fieldTimestamps).
class ResolveFieldConflictUseCase {
  TransactionEntity call({
    required TransactionEntity local,
    required TransactionEntity remote,
  }) {
    // Handle soft-deletion precedence
    if (local.sync.isDeleted || remote.sync.isDeleted) {
      final localDeleteTime =
          local.sync.deletedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final remoteDeleteTime =
          remote.sync.deletedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      if (remoteDeleteTime.isAfter(localDeleteTime)) {
        return remote.copyWith(
          sync: remote.sync.copyWith(syncStatus: SyncStatus.synced),
        );
      }
      return local;
    }

    final localMap = local.toMergeableMap();
    final remoteMap = remote.toMergeableMap();
    final mergedMap = <String, dynamic>{};
    final mergedFieldTimestamps = <String, DateTime>{};

    for (final field in localMap.keys) {
      final localTime =
          local.sync.fieldTimestamps[field] ?? local.sync.updatedAt;
      final remoteTime =
          remote.sync.fieldTimestamps[field] ?? remote.sync.updatedAt;

      if (remoteTime.isAfter(localTime)) {
        mergedMap[field] = remoteMap[field];
        mergedFieldTimestamps[field] = remoteTime;
      } else {
        mergedMap[field] = localMap[field];
        mergedFieldTimestamps[field] = localTime;
      }
    }

    final latestUpdatedAt = remote.sync.updatedAt.isAfter(local.sync.updatedAt)
        ? remote.sync.updatedAt
        : local.sync.updatedAt;

    return TransactionEntity(
      sync: local.sync.copyWith(
        updatedAt: latestUpdatedAt,
        fieldTimestamps: mergedFieldTimestamps,
        syncStatus: SyncStatus.pendingUpdate,
      ),
      amount: (mergedMap['amount'] as num).toDouble(),
      type: TransactionType.values.byName(mergedMap['type'] as String),
      categoryId: mergedMap['categoryId'] as String,
      accountId: mergedMap['accountId'] as String,
      note: mergedMap['note'] as String,
      date: DateTime.parse(mergedMap['date'] as String),
      attachmentPath: mergedMap['attachmentPath'] as String?,
      isRecurring: mergedMap['isRecurring'] as bool,
      recurrenceFrequency: RecurrenceFrequency.values.byName(
        mergedMap['recurrenceFrequency'] as String,
      ),
    );
  }
}
