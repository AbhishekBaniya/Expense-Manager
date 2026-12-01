/*
import 'package:expense_manager/app/core/services/local_notification_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/sync_metadata.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/i_transaction_repository.dart';

class TransactionController extends GetxController {
  final ITransactionRepository _transactionRepo;
  final String Function() _currentUserIdProvider;
  final _uuid = const Uuid();

  static const int _pageSize = 50;

  final transactions = <TransactionEntity>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasMore = true.obs;

  // Combinable Filter State
  final selectedType = Rxn<TransactionType>();
  final selectedCategoryId = RxnString();
  final selectedAccountId = RxnString();
  final startDate = Rxn<DateTime>();
  final endDate = Rxn<DateTime>();
  final minAmount = RxnDouble();
  final maxAmount = RxnDouble();
  final searchQuery = ''.obs;

  TransactionController({
    required ITransactionRepository transactionRepo,
    required String Function() currentUserIdProvider,
  }) : _transactionRepo = transactionRepo,
       _currentUserIdProvider = currentUserIdProvider;

  @override
  void onInit() {
    super.onInit();
    debounce(
      searchQuery,
      (_) => refreshList(),
      time: const Duration(milliseconds: 300),
    );
    refreshList();
  }

  TransactionFilter get _activeFilter => TransactionFilter(
    type: selectedType.value,
    categoryId: selectedCategoryId.value,
    accountId: selectedAccountId.value,
    startDate: startDate.value,
    endDate: endDate.value,
    minAmount: minAmount.value,
    maxAmount: maxAmount.value,
    searchQuery: searchQuery.value,
  );

  Future<void> refreshList() async {
    isLoading.value = true;
    hasMore.value = true;
    try {
      final firstPage = await _transactionRepo.getTransactionsPaginated(
        limit: _pageSize,
        offset: 0,
        filter: _activeFilter,
      );
      transactions.assignAll(firstPage);
      hasMore.value = firstPage.length == _pageSize;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadNextPage() async {
    if (isLoadingMore.value || !hasMore.value) return;
    isLoadingMore.value = true;
    try {
      final nextPage = await _transactionRepo.getTransactionsPaginated(
        limit: _pageSize,
        offset: transactions.length,
        filter: _activeFilter,
      );
      transactions.addAll(nextPage);
      hasMore.value = nextPage.length == _pageSize;
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<void> createTransaction({
    required double amount,
    required TransactionType type,
    required String categoryId,
    required String accountId,
    required String note,
    required DateTime date,
    String? attachmentPath,
    bool isRecurring = false,
    RecurrenceFrequency recurrenceFrequency = RecurrenceFrequency.none,
  }) async {
    final now = DateTime.now().toUtc();
    final entity = TransactionEntity(
      sync: SyncMetadata(
        id: _uuid.v4(),
        userId: _currentUserIdProvider(),
        createdAt: now,
        updatedAt: now,
        fieldTimestamps: const {},
      ),
      amount: amount,
      type: type,
      categoryId: categoryId,
      accountId: accountId,
      note: note,
      date: date,
      attachmentPath: attachmentPath,
      isRecurring: isRecurring,
      recurrenceFrequency: recurrenceFrequency,
    );

    await _transactionRepo.addTransaction(entity);
    await refreshList();
    if (entity.isRecurring) {
      await Get.find<ILocalNotificationService>().scheduleRecurringDueReminder(
        entity,
      );
    }
  }

  Future<void> editTransaction(TransactionEntity updated) async {
    await _transactionRepo.updateTransaction(updated);
    await refreshList();
  }

  Future<void> deleteWithUndo(TransactionEntity tx) async {
    await _transactionRepo.softDeleteTransaction(tx.sync.id);
    transactions.removeWhere((item) => item.sync.id == tx.sync.id);

    Get.snackbar(
      'Transaction Deleted',
      '${tx.note.isEmpty ? "Entry" : tx.note} removed',
      mainButton: TextButton(
        onPressed: () async {
          await _transactionRepo.restoreTransaction(tx.sync.id);
          await refreshList();
          if (Get.isSnackbarOpen) Get.back();
        },
        child: const Text('UNDO'),
      ),
      duration: const Duration(seconds: 4),
    );
  }

  void clearFilters() {
    selectedType.value = null;
    selectedCategoryId.value = null;
    selectedAccountId.value = null;
    startDate.value = null;
    endDate.value = null;
    minAmount.value = null;
    maxAmount.value = null;
    searchQuery.value = '';
    refreshList();
  }
}
*/
import 'package:expense_manager/app/core/services/local_notification_service.dart';
import 'package:expense_manager/app/core/utils/enums.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/sync_metadata.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/i_transaction_repository.dart';
import 'dashboard_controller.dart';

class TransactionController extends GetxController {
  final ITransactionRepository _transactionRepo;
  final String Function() _currentUserIdProvider;
  final _uuid = const Uuid();

  static const int _pageSize = 50;

  final transactions = <TransactionEntity>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasMore = true.obs;

  // Combinable Filter State
  final selectedType = Rxn<TransactionType>();
  final selectedCategoryId = RxnString();
  final selectedAccountId = RxnString();
  final startDate = Rxn<DateTime>();
  final endDate = Rxn<DateTime>();
  final minAmount = RxnDouble();
  final maxAmount = RxnDouble();
  final searchQuery = ''.obs;

  TransactionController({
    required ITransactionRepository transactionRepo,
    required String Function() currentUserIdProvider,
  }) : _transactionRepo = transactionRepo,
       _currentUserIdProvider = currentUserIdProvider;

  @override
  void onInit() {
    super.onInit();
    debounce(
      searchQuery,
      (_) => refreshList(),
      time: const Duration(milliseconds: 300),
    );
    refreshList();
  }

  TransactionFilter get _activeFilter => TransactionFilter(
    type: selectedType.value,
    categoryId: selectedCategoryId.value,
    accountId: selectedAccountId.value,
    startDate: startDate.value,
    endDate: endDate.value,
    minAmount: minAmount.value,
    maxAmount: maxAmount.value,
    searchQuery: searchQuery.value,
  );

  Future<void> refreshList() async {
    isLoading.value = true;
    hasMore.value = true;
    try {
      final firstPage = await _transactionRepo.getTransactionsPaginated(
        limit: _pageSize,
        offset: 0,
        filter: _activeFilter,
      );
      transactions.assignAll(firstPage);
      hasMore.value = firstPage.length == _pageSize;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadNextPage() async {
    if (isLoadingMore.value || !hasMore.value) return;
    isLoadingMore.value = true;
    try {
      final nextPage = await _transactionRepo.getTransactionsPaginated(
        limit: _pageSize,
        offset: transactions.length,
        filter: _activeFilter,
      );
      transactions.addAll(nextPage);
      hasMore.value = nextPage.length == _pageSize;
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<void> createTransaction({
    required double amount,
    required TransactionType type,
    required String categoryId,
    required String accountId,
    required String note,
    required DateTime date,
    String? attachmentPath,
    bool isRecurring = false,
    RecurrenceFrequency recurrenceFrequency = RecurrenceFrequency.none,
  }) async {
    final now = DateTime.now().toUtc();
    final entity = TransactionEntity(
      sync: SyncMetadata(
        id: _uuid.v4(),
        userId: _currentUserIdProvider(),
        createdAt: now,
        updatedAt: now,
        fieldTimestamps: const {},
      ),
      amount: amount,
      type: type,
      categoryId: categoryId,
      accountId: accountId,
      note: note,
      date: date,
      attachmentPath: attachmentPath,
      isRecurring: isRecurring,
      recurrenceFrequency: recurrenceFrequency,
    );

    await _transactionRepo.addTransaction(entity);
    await refreshList();

    // 1. Added here:
    if (Get.isRegistered<DashboardController>()) {
      await Get.find<DashboardController>().recalculateDashboardMetrics();
    }

    if (entity.isRecurring) {
      await Get.find<ILocalNotificationService>().scheduleRecurringDueReminder(
        entity,
      );
    }
  }

  Future<void> editTransaction(TransactionEntity updated) async {
    await _transactionRepo.updateTransaction(updated);
    await refreshList();

    // 2. Added here:
    if (Get.isRegistered<DashboardController>()) {
      await Get.find<DashboardController>().recalculateDashboardMetrics();
    }
  }

  Future<void> deleteWithUndo(TransactionEntity tx) async {
    await _transactionRepo.softDeleteTransaction(tx.sync.id);
    transactions.removeWhere((item) => item.sync.id == tx.sync.id);

    // 3. Added here:
    if (Get.isRegistered<DashboardController>()) {
      await Get.find<DashboardController>().recalculateDashboardMetrics();
    }

    Get.snackbar(
      'Transaction Deleted',
      '${tx.note.isEmpty ? "Entry" : tx.note} removed',
      mainButton: TextButton(
        onPressed: () async {
          await _transactionRepo.restoreTransaction(tx.sync.id);
          await refreshList();

          // 4. Added here (for Undo):
          if (Get.isRegistered<DashboardController>()) {
            await Get.find<DashboardController>().recalculateDashboardMetrics();
          }

          if (Get.isSnackbarOpen) Get.back();
        },
        child: const Text('UNDO'),
      ),
      duration: const Duration(seconds: 4),
    );
  }

  void clearFilters() {
    selectedType.value = null;
    selectedCategoryId.value = null;
    selectedAccountId.value = null;
    startDate.value = null;
    endDate.value = null;
    minAmount.value = null;
    maxAmount.value = null;
    searchQuery.value = '';
    refreshList();
  }
}
