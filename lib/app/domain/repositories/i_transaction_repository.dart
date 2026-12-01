import 'package:expense_manager/app/core/utils/enums.dart';

import '../entities/transaction_entity.dart';

class TransactionFilter {
  final TransactionType? type;
  final String? categoryId;
  final String? accountId;
  final DateTime? startDate;
  final DateTime? endDate;
  final double? minAmount;
  final double? maxAmount;
  final String? searchQuery;

  const TransactionFilter({
    this.type,
    this.categoryId,
    this.accountId,
    this.startDate,
    this.endDate,
    this.minAmount,
    this.maxAmount,
    this.searchQuery,
  });
}

abstract interface class ITransactionRepository {
  /// Paginated query for smooth 10,000+ row scrolling without loading all into RAM.
  Future<List<TransactionEntity>> getTransactionsPaginated({
    required int limit,
    required int offset,
    TransactionFilter? filter,
  });

  Stream<List<TransactionEntity>> watchRecentTransactions({int limit = 10});

  Future<TransactionEntity?> getTransactionById(String id);

  Future<void> addTransaction(TransactionEntity transaction);

  Future<void> updateTransaction(TransactionEntity transaction);

  /// Soft-deletes if already synced, or hard-deletes if never synced.
  Future<void> softDeleteTransaction(String id);

  Future<void> restoreTransaction(String id);
}
