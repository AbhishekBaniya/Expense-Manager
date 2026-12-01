import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:expense_manager/app/core/utils/enums.dart';
import 'package:uuid/uuid.dart';

import '../../data/datasources/local/app_database.dart';
import '../../domain/entities/transaction_entity.dart';

class StressTestSeeder {
  final AppDatabase _db;
  final _uuid = const Uuid();
  final _random = Random(42);

  static const _expenseCategories = [
    'food',
    'travel',
    'shopping',
    'bills',
    'rent',
    'entertainment',
    'health',
    'education',
    'subscription',
    'other',
  ];

  static const _incomeCategories = [
    'salary',
    'freelance',
    'business',
    'investment',
    'gift',
  ];

  static const _accounts = [
    'cash',
    'bank_account',
    'credit_card',
    'wallet',
    'savings_account',
  ];

  static const _sampleNotes = [
    'Metro & Auto Commute',
    'Swiggy Lunch Order',
    'Grocery & Vegetables',
    'Electricity Bill',
    'Broadband Recharge',
    'Coffee & Snacks',
    'Pharmacy Medicines',
    'Online Course Fee',
    'Movie Tickets',
    'Monthly Apartment Rent',
    'Client Milestone Payout',
    'Mutual Fund Dividend',
  ];

  StressTestSeeder(this._db);

  /// Seeds [count] transactions (default 10,000) in a single SQLite batch
  /// and returns the elapsed time in milliseconds.
  Future<int> seedTransactions({
    required String userId,
    int count = 10000,
  }) async {
    final stopwatch = Stopwatch()..start();
    final now = DateTime.now().toUtc();

    final companions = List<TransactionsTableCompanion>.generate(count, (i) {
      final isIncome = i % 7 == 0; // ~14% income, ~86% expenses
      final type = isIncome ? TransactionType.income : TransactionType.expense;
      final categoryList = isIncome ? _incomeCategories : _expenseCategories;
      final categoryId = categoryList[_random.nextInt(categoryList.length)];
      final accountId = _accounts[_random.nextInt(_accounts.length)];

      // Spread dates across the past 365 days
      final txDate = now.subtract(
        Duration(
          days: _random.nextInt(365),
          hours: _random.nextInt(24),
          minutes: _random.nextInt(60),
        ),
      );

      final amount = isIncome
          ? (5000 + _random.nextInt(45000)).toDouble()
          : (50 + _random.nextInt(4950)).toDouble();

      final note =
          '${_sampleNotes[_random.nextInt(_sampleNotes.length)]} #${i + 1}';

      final encodedFieldTimes = jsonEncode({
        'amount': txDate.toIso8601String(),
        'type': txDate.toIso8601String(),
        'categoryId': txDate.toIso8601String(),
        'accountId': txDate.toIso8601String(),
        'note': txDate.toIso8601String(),
        'date': txDate.toIso8601String(),
      });

      return TransactionsTableCompanion.insert(
        id: _uuid.v4(),
        userId: userId,
        createdAt: txDate,
        updatedAt: txDate,
        fieldTimestampsJson: encodedFieldTimes,
        // Marked 'synced' so demo stress-testing doesn't burn 10k Firestore writes
        syncStatus: SyncStatus.synced.name,
        amount: amount,
        type: type.name,
        categoryId: categoryId,
        accountId: accountId,
        note: Value(note),
        date: txDate,
      );
    });

    // Insert in chunks of 1,000 inside a single atomic DB batch
    await _db.batch((batch) {
      const chunkSize = 1000;
      for (var start = 0; start < companions.length; start += chunkSize) {
        final end = (start + chunkSize < companions.length)
            ? start + chunkSize
            : companions.length;
        batch.insertAll(
          _db.transactionsTable,
          companions.sublist(start, end),
          mode: InsertMode.insertOrReplace,
        );
      }
    });

    stopwatch.stop();
    return stopwatch.elapsedMilliseconds;
  }

  /// Clears all local transactions for a clean reset before recording demos.
  Future<void> clearAllLocalTransactions(String userId) async {
    await (_db.delete(
      _db.transactionsTable,
    )..where((t) => t.userId.equals(userId))).go();
  }
}
