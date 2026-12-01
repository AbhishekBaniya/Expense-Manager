import 'package:expense_manager/app/core/utils/enums.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/transaction_entity.dart';
import '../controllers/dashboard_controller.dart';
import 'add_transaction_sheet.dart';

class DashboardPage extends GetView<DashboardController> {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

    return Obx(() {
      final usedPct = controller.budgetUsedPercent;
      final isOverBudget = controller.remainingBudget < 0;

      return RefreshIndicator(
        onRefresh: controller.recalculateDashboardMetrics,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 1. Balance & Income/Expense Summary Card
            Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Balance',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      currency.format(controller.currentBalance),
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryPill(
                            label: 'Income',
                            amount: currency.format(
                              controller.totalIncome.value,
                            ),
                            icon: Icons.arrow_downward,
                            color: Colors.green.shade700,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _SummaryPill(
                            label: 'Expenses',
                            amount: currency.format(
                              controller.totalExpenses.value,
                            ),
                            icon: Icons.arrow_upward,
                            color: Colors.red.shade700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 2. Monthly Budget Progress & Threshold Warning
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Monthly Budget',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          '${usedPct.toStringAsFixed(1)}% Used',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isOverBudget
                                ? Theme.of(context).colorScheme.error
                                : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: (usedPct / 100).clamp(0.0, 1.0),
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(8),
                      color: isOverBudget
                          ? Theme.of(context).colorScheme.error
                          : (usedPct >= 75 ? Colors.orange : Colors.green),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Budget: ${currency.format(controller.monthlyBudget.value)}',
                        ),
                        Text(
                          isOverBudget
                              ? 'Exceeded by ${currency.format(controller.remainingBudget.abs())}'
                              : 'Remaining: ${currency.format(controller.remainingBudget)}',
                          style: TextStyle(
                            color: isOverBudget
                                ? Theme.of(context).colorScheme.error
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 3. Algorithmic Smart Insights (Local, No External AI)
            if (controller.smartInsights.isNotEmpty) ...[
              Text(
                'Smart Insights',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ...controller.smartInsights.map(
                (insight) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(
                      Icons.lightbulb_outline,
                      color: Colors.amber,
                    ),
                    title: Text(insight, style: const TextStyle(fontSize: 13)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // 4. Recent Transactions Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Transactions',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                FilledButton.tonalIcon(
                  onPressed: () => Get.bottomSheet(
                    const AddTransactionSheet(),
                    isScrollControlled: true,
                    backgroundColor: Theme.of(context).colorScheme.surface,
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Quick Add'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (controller.recentTransactions.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text(
                    'No transactions yet. Tap + to add your first entry!',
                  ),
                ),
              )
            else
              ...controller.recentTransactions.map((tx) {
                final isIncome = tx.type == TransactionType.income;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    child: Icon(
                      isIncome ? Icons.south_west : Icons.north_east,
                      color: isIncome ? Colors.green : Colors.red,
                    ),
                  ),
                  title: Text(
                    tx.note.isEmpty ? tx.categoryId.capitalizeFirst! : tx.note,
                  ),
                  subtitle: Text(
                    '${tx.categoryId.capitalizeFirst} • ${DateFormat.yMMMd().format(tx.date)}',
                  ),
                  trailing: Text(
                    '${isIncome ? '+' : '-'}${currency.format(tx.amount)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isIncome ? Colors.green : Colors.red,
                    ),
                  ),
                );
              }),
          ],
        ),
      );
    });
  }
}

class _SummaryPill extends StatelessWidget {
  final String label;
  final String amount;
  final IconData icon;
  final Color color;

  const _SummaryPill({
    required this.label,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.labelSmall),
                Text(
                  amount,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
