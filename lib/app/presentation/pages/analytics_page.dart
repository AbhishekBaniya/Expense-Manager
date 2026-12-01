import 'package:expense_manager/app/core/utils/enums.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/dashboard_controller.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  String _range = 'Month';

  @override
  Widget build(BuildContext context) {
    final dashCtrl = Get.find<DashboardController>();

    return Obx(() {
      final expenses = dashCtrl.recentTransactions
          .where((t) => t.type == TransactionType.expense)
          .toList();

      final categoryTotals = <String, double>{};
      for (final tx in expenses) {
        categoryTotals[tx.categoryId] =
            (categoryTotals[tx.categoryId] ?? 0) + tx.amount;
      }

      final colors = [
        Colors.teal,
        Colors.orange,
        Colors.indigo,
        Colors.pink,
        Colors.amber,
        Colors.cyan,
      ];

      int colorIdx = 0;
      final pieSections = categoryTotals.entries.map((entry) {
        final color = colors[colorIdx++ % colors.length];
        return PieChartSectionData(
          value: entry.value,
          title:
              '${entry.key.capitalizeFirst}\n₹${entry.value.toStringAsFixed(0)}',
          radius: 75,
          color: color,
          titleStyle: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        );
      }).toList();

      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Week', label: Text('Week')),
              ButtonSegment(value: 'Month', label: Text('Month')),
              ButtonSegment(value: '3 Months', label: Text('3M')),
              ButtonSegment(value: 'Year', label: Text('Year')),
            ],
            selected: {_range},
            onSelectionChanged: (s) => setState(() => _range = s.first),
          ),
          const SizedBox(height: 20),

          // Category Breakdown Donut Chart
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Category Breakdown ($_range)',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 220,
                    child: pieSections.isEmpty
                        ? const Center(child: Text('No expense data to chart'))
                        : PieChart(
                            PieChartData(
                              sections: pieSections,
                              centerSpaceRadius: 36,
                              sectionsSpace: 2,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Income vs Expenses Bar Chart
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Income vs Expenses',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 200,
                    child: BarChart(
                      BarChartData(
                        borderData: FlBorderData(show: false),
                        barGroups: [
                          BarChartGroupData(
                            x: 0,
                            barRods: [
                              BarChartRodData(
                                toY: dashCtrl.totalIncome.value,
                                color: Colors.green,
                                width: 28,
                              ),
                            ],
                          ),
                          BarChartGroupData(
                            x: 1,
                            barRods: [
                              BarChartRodData(
                                toY: dashCtrl.totalExpenses.value,
                                color: Colors.red,
                                width: 28,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }
}
