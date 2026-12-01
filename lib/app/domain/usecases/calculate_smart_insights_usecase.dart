import 'package:expense_manager/app/core/utils/enums.dart';

import '../entities/transaction_entity.dart';

/// Pure algorithmic Smart Insights generator (no external AI API).
class CalculateSmartInsightsUseCase {
  List<String> call({
    required List<TransactionEntity> currentMonthTransactions,
    required List<TransactionEntity> previousMonthTransactions,
    required Map<String, String> categoryNamesById,
    required double? monthlyBudgetLimit,
    required DateTime now,
    String currencySymbol = '\$',
  }) {
    final insights = <String>[];

    final currentExpenses = currentMonthTransactions
        .where((t) => t.type == TransactionType.expense && !t.sync.isDeleted)
        .toList();
    final prevExpenses = previousMonthTransactions
        .where((t) => t.type == TransactionType.expense && !t.sync.isDeleted)
        .toList();

    final currentTotal = currentExpenses.fold<double>(
      0,
      (sum, t) => sum + t.amount,
    );
    final prevTotal = prevExpenses.fold<double>(0, (sum, t) => sum + t.amount);

    // 1. Month-over-Month comparison
    if (prevTotal > 0 && currentTotal > 0) {
      final percentChange = ((currentTotal - prevTotal) / prevTotal) * 100;
      if (percentChange > 0) {
        insights.add(
          'You spent ${percentChange.toStringAsFixed(0)}% more this month than last month.',
        );
      } else if (percentChange < 0) {
        insights.add(
          'Your spending decreased by ${percentChange.abs().toStringAsFixed(0)}% compared with last month.',
        );
      }
    }

    // 2. Highest expense category
    if (currentExpenses.isNotEmpty) {
      final byCategory = <String, double>{};
      for (final tx in currentExpenses) {
        byCategory[tx.categoryId] =
            (byCategory[tx.categoryId] ?? 0) + tx.amount;
      }
      final topEntry = byCategory.entries.reduce(
        (a, b) => a.value > b.value ? a : b,
      );
      final categoryName = categoryNamesById[topEntry.key] ?? 'Other';
      insights.add(
        '$categoryName is your highest expense category this month.',
      );
    }

    // 3. Budget utilization insight
    if (monthlyBudgetLimit != null && monthlyBudgetLimit > 0) {
      final usedPct = (currentTotal / monthlyBudgetLimit) * 100;
      insights.add(
        'You have spent ${usedPct.toStringAsFixed(0)}% of your monthly budget.',
      );
    }

    // 4. Average daily spending
    if (currentTotal > 0 && now.day > 0) {
      final avgDaily = currentTotal / now.day;
      insights.add(
        'Your average daily spending this month is $currencySymbol${avgDaily.toStringAsFixed(2)}.',
      );
    }

    return insights;
  }
}
