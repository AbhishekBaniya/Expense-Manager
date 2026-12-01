import 'package:expense_manager/app/presentation/controllers/sync_controller.dart';
import 'package:expense_manager/app/presentation/pages/add_transaction_sheet.dart';
import 'package:expense_manager/app/presentation/pages/analytics_page.dart';
import 'package:expense_manager/app/presentation/pages/dashboard_page.dart';
import 'package:expense_manager/app/presentation/pages/settings_page.dart';
import 'package:expense_manager/app/presentation/pages/transactions_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    DashboardPage(),
    AnalyticsPage(),
    TransactionsPage(),
    SettingsPage(),
  ];

  void _openAddTransactionModal() {
    Get.bottomSheet(
      const AddTransactionSheet(),
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final syncController = Get.find<SyncController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Manager'),
        actions: [
          Obx(
            () => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ActionChip(
                avatar: const Icon(Icons.sync, size: 16),
                label: Text(
                  syncController.statusLabel,
                  style: const TextStyle(fontSize: 12),
                ),
                onPressed: syncController.syncNow,
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex >= 2
            ? _selectedIndex + 1
            : _selectedIndex,
        onDestinationSelected: (index) {
          if (index == 2) {
            _openAddTransactionModal();
            return;
          }
          setState(() {
            _selectedIndex = index > 2 ? index - 1 : index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Analytics',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle, size: 34),
            label: 'Add',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Transactions',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
