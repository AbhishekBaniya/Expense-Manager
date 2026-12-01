import 'dart:async';

import 'package:expense_manager/app/core/services/local_notification_service.dart';
import 'package:expense_manager/app/core/utils/enums.dart';
import 'package:get/get.dart';

import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/i_transaction_repository.dart';
import '../../domain/usecases/calculate_smart_insights_usecase.dart';

class DashboardController extends GetxController {
  final ITransactionRepository _transactionRepo;
  final CalculateSmartInsightsUseCase _insightsUseCase;

  StreamSubscription<List<TransactionEntity>>? _recentSub;

  final recentTransactions = <TransactionEntity>[].obs;
  final totalIncome = 0.0.obs;
  final totalExpenses = 0.0.obs;
  final monthlyBudget =
      50000.0.obs; // Default ₹50,000; configurable in Settings
  final smartInsights = <String>[].obs;

  DashboardController({
    required ITransactionRepository transactionRepo,
    required CalculateSmartInsightsUseCase insightsUseCase,
  }) : _transactionRepo = transactionRepo,
       _insightsUseCase = insightsUseCase;

  double get currentBalance => totalIncome.value - totalExpenses.value;
  double get remainingBudget => monthlyBudget.value - totalExpenses.value;
  double get budgetUsedPercent => monthlyBudget.value <= 0
      ? 0
      : (totalExpenses.value / monthlyBudget.value) * 100;

  @override
  void onInit() {
    super.onInit();
    // Reactive stream directly from Encrypted Drift DB (never waits on network)
    _recentSub = _transactionRepo.watchRecentTransactions(limit: 10).listen((
      list,
    ) {
      recentTransactions.assignAll(list);
      recalculateDashboardMetrics();
    });
  }

  void restartStreamForCurrentUser() {
    _recentSub?.cancel();
    _recentSub = _transactionRepo.watchRecentTransactions(limit: 10).listen((
      list,
    ) {
      recentTransactions.assignAll(list);
      recalculateDashboardMetrics();
    });
    recalculateDashboardMetrics();
  }

  Future<void> recalculateDashboardMetrics() async {
    final now = DateTime.now();
    // Query the FULL calendar month (from 1st at 00:00:00 up to 1st of next month)
    final startOfMonth = DateTime(now.year, now.month, 1);
    final startOfNextMonth = DateTime(now.year, now.month + 1, 1);
    final startOfPrevMonth = DateTime(now.year, now.month - 1, 1);

    final currentMonthTxs = await _transactionRepo.getTransactionsPaginated(
      limit: 50000,
      offset: 0,
      filter: TransactionFilter(
        startDate: startOfMonth,
        endDate: startOfNextMonth.subtract(const Duration(milliseconds: 1)),
      ),
    );

    final prevMonthTxs = await _transactionRepo.getTransactionsPaginated(
      limit: 50000,
      offset: 0,
      filter: TransactionFilter(
        startDate: startOfPrevMonth,
        endDate: startOfMonth.subtract(const Duration(milliseconds: 1)),
      ),
    );

    double incomeSum = 0;
    double expenseSum = 0;
    for (final tx in currentMonthTxs) {
      if (tx.type == TransactionType.income) {
        incomeSum += tx.amount;
      } else {
        expenseSum += tx.amount;
      }
    }

    totalIncome.value = incomeSum;
    totalExpenses.value = expenseSum;

    smartInsights.assignAll(
      _insightsUseCase(
        currentMonthTransactions: currentMonthTxs,
        previousMonthTransactions: prevMonthTxs,
        categoryNamesById: const {
          'food': 'Food',
          'travel': 'Travel',
          'shopping': 'Shopping',
          'bills': 'Bills',
          'rent': 'Rent',
          'entertainment': 'Entertainment',
          'health': 'Health',
          'education': 'Education',
          'subscription': 'Subscription',
        },
        monthlyBudgetLimit: monthlyBudget.value,
        now: now,
        currencySymbol: '₹',
      ),
    );

    // Evaluate 50%, 75%, 90%, 100% budget warning notifications
    if (Get.isRegistered<ILocalNotificationService>()) {
      await Get.find<ILocalNotificationService>()
          .evaluateAndNotifyBudgetThresholds(
            totalExpenses: expenseSum,
            monthlyBudget: monthlyBudget.value,
            now: now,
            currencySymbol: '₹',
          );
    }
  }

  /*Future<void> recalculateDashboardMetrics() async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final startOfPrevMonth = DateTime(now.year, now.month - 1, 1);

    final currentMonthTxs = await _transactionRepo.getTransactionsPaginated(
      limit: 5000,
      offset: 0,
      filter: TransactionFilter(startDate: startOfMonth, endDate: now),
    );

    final prevMonthTxs = await _transactionRepo.getTransactionsPaginated(
      limit: 5000,
      offset: 0,
      filter: TransactionFilter(
        startDate: startOfPrevMonth,
        endDate: startOfMonth.subtract(const Duration(seconds: 1)),
      ),
    );

    double incomeSum = 0;
    double expenseSum = 0;
    for (final tx in currentMonthTxs) {
      if (tx.type == TransactionType.income) {
        incomeSum += tx.amount;
      } else {
        expenseSum += tx.amount;
      }
    }

    totalIncome.value = incomeSum;
    totalExpenses.value = expenseSum;

    smartInsights.assignAll(
      _insightsUseCase(
        currentMonthTransactions: currentMonthTxs,
        previousMonthTransactions: prevMonthTxs,
        categoryNamesById: const {
          'food': 'Food',
          'travel': 'Travel',
          'shopping': 'Shopping',
          'bills': 'Bills',
          'rent': 'Rent',
          'entertainment': 'Entertainment',
          'health': 'Health',
          'education': 'Education',
          'subscription': 'Subscription',
        },
        monthlyBudgetLimit: monthlyBudget.value,
        now: now,
        currencySymbol: '₹',
      ),
    );
    await Get.find<ILocalNotificationService>()
        .evaluateAndNotifyBudgetThresholds(
          totalExpenses: expenseSum,
          monthlyBudget: monthlyBudget.value,
          now: now,
          currencySymbol: '₹',
        );
  }*/

  @override
  void onClose() {
    _recentSub?.cancel();
    super.onClose();
  }
}
