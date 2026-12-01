import 'package:equatable/equatable.dart';
import 'package:expense_manager/app/core/utils/enums.dart';

import 'sync_metadata.dart';

class TransactionEntity extends Equatable {
  final SyncMetadata sync;
  final double amount;
  final TransactionType type;
  final String categoryId;
  final String accountId;
  final String note;
  final DateTime date;
  final String? attachmentPath;
  final bool isRecurring;
  final RecurrenceFrequency recurrenceFrequency;

  const TransactionEntity({
    required this.sync,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.accountId,
    this.note = '',
    required this.date,
    this.attachmentPath,
    this.isRecurring = false,
    this.recurrenceFrequency = RecurrenceFrequency.none,
  });

  /// Converts mutable fields to a map for field-level conflict merging.
  Map<String, dynamic> toMergeableMap() => {
    'amount': amount,
    'type': type.name,
    'categoryId': categoryId,
    'accountId': accountId,
    'note': note,
    'date': date.toIso8601String(),
    'attachmentPath': attachmentPath,
    'isRecurring': isRecurring,
    'recurrenceFrequency': recurrenceFrequency.name,
  };

  TransactionEntity copyWith({
    SyncMetadata? sync,
    double? amount,
    TransactionType? type,
    String? categoryId,
    String? accountId,
    String? note,
    DateTime? date,
    String? attachmentPath,
    bool? isRecurring,
    RecurrenceFrequency? recurrenceFrequency,
  }) {
    return TransactionEntity(
      sync: sync ?? this.sync,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      accountId: accountId ?? this.accountId,
      note: note ?? this.note,
      date: date ?? this.date,
      attachmentPath: attachmentPath ?? this.attachmentPath,
      isRecurring: isRecurring ?? this.isRecurring,
      recurrenceFrequency: recurrenceFrequency ?? this.recurrenceFrequency,
    );
  }

  @override
  List<Object?> get props => [
    sync,
    amount,
    type,
    categoryId,
    accountId,
    note,
    date,
    attachmentPath,
    isRecurring,
    recurrenceFrequency,
  ];
}
