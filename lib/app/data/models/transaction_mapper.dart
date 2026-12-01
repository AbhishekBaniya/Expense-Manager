import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';
import 'package:expense_manager/app/core/utils/enums.dart';

import '../../domain/entities/sync_metadata.dart';
import '../../domain/entities/transaction_entity.dart';
import '../datasources/local/app_database.dart';

class TransactionMapper {
  static TransactionEntity fromDrift(TransactionsTableData row) {
    final rawMap = jsonDecode(row.fieldTimestampsJson) as Map<String, dynamic>;
    final fieldTimestamps = rawMap.map(
      (k, v) => MapEntry(k, DateTime.parse(v as String)),
    );

    return TransactionEntity(
      sync: SyncMetadata(
        id: row.id,
        userId: row.userId,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
        fieldTimestamps: fieldTimestamps,
        deletedAt: row.deletedAt,
        syncStatus: SyncStatus.values.byName(row.syncStatus),
      ),
      amount: row.amount,
      type: TransactionType.values.byName(row.type),
      categoryId: row.categoryId,
      accountId: row.accountId,
      note: row.note,
      date: row.date,
      attachmentPath: row.attachmentPath,
      isRecurring: row.isRecurring,
      recurrenceFrequency: RecurrenceFrequency.values.byName(
        row.recurrenceFrequency,
      ),
    );
  }

  static TransactionsTableCompanion toDriftCompanion(TransactionEntity entity) {
    final encodedTimestamps = jsonEncode(
      entity.sync.fieldTimestamps.map(
        (k, v) => MapEntry(k, v.toUtc().toIso8601String()),
      ),
    );

    return TransactionsTableCompanion(
      id: Value(entity.sync.id),
      userId: Value(entity.sync.userId),
      createdAt: Value(entity.sync.createdAt.toUtc()),
      updatedAt: Value(entity.sync.updatedAt.toUtc()),
      fieldTimestampsJson: Value(encodedTimestamps),
      deletedAt: Value(entity.sync.deletedAt?.toUtc()),
      syncStatus: Value(entity.sync.syncStatus.name),
      amount: Value(entity.amount),
      type: Value(entity.type.name),
      categoryId: Value(entity.categoryId),
      accountId: Value(entity.accountId),
      note: Value(entity.note),
      date: Value(entity.date.toUtc()),
      attachmentPath: Value(entity.attachmentPath),
      isRecurring: Value(entity.isRecurring),
      recurrenceFrequency: Value(entity.recurrenceFrequency.name),
    );
  }

  static Map<String, dynamic> toFirestore(TransactionEntity entity) {
    return {
      'id': entity.sync.id,
      'userId': entity.sync.userId,
      'createdAt': Timestamp.fromDate(entity.sync.createdAt.toUtc()),
      'updatedAt': Timestamp.fromDate(entity.sync.updatedAt.toUtc()),
      'fieldTimestamps': entity.sync.fieldTimestamps.map(
        (k, v) => MapEntry(k, v.toUtc().toIso8601String()),
      ),
      'deletedAt': entity.sync.deletedAt != null
          ? Timestamp.fromDate(entity.sync.deletedAt!.toUtc())
          : null,
      'amount': entity.amount,
      'type': entity.type.name,
      'categoryId': entity.categoryId,
      'accountId': entity.accountId,
      'note': entity.note,
      'date': Timestamp.fromDate(entity.date.toUtc()),
      'attachmentPath': entity.attachmentPath,
      'isRecurring': entity.isRecurring,
      'recurrenceFrequency': entity.recurrenceFrequency.name,
    };
  }

  static TransactionEntity fromFirestore(Map<String, dynamic> json) {
    final rawFieldTimes =
        (json['fieldTimestamps'] as Map<String, dynamic>?) ?? {};
    final fieldTimestamps = rawFieldTimes.map(
      (k, v) => MapEntry(k, DateTime.parse(v as String).toUtc()),
    );

    return TransactionEntity(
      sync: SyncMetadata(
        id: json['id'] as String,
        userId: json['userId'] as String,
        createdAt: (json['createdAt'] as Timestamp).toDate().toUtc(),
        updatedAt: (json['updatedAt'] as Timestamp).toDate().toUtc(),
        fieldTimestamps: fieldTimestamps,
        deletedAt: json['deletedAt'] != null
            ? (json['deletedAt'] as Timestamp).toDate().toUtc()
            : null,
        syncStatus: SyncStatus.synced,
      ),
      amount: (json['amount'] as num).toDouble(),
      type: TransactionType.values.byName(json['type'] as String),
      categoryId: json['categoryId'] as String,
      accountId: json['accountId'] as String,
      note: (json['note'] as String?) ?? '',
      date: (json['date'] as Timestamp).toDate().toUtc(),
      attachmentPath: json['attachmentPath'] as String?,
      isRecurring: (json['isRecurring'] as bool?) ?? false,
      recurrenceFrequency: RecurrenceFrequency.values.byName(
        (json['recurrenceFrequency'] as String?) ?? 'none',
      ),
    );
  }
}
