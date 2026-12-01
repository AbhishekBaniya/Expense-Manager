import 'dart:convert';
import 'dart:io';

import 'package:expense_manager/app/core/utils/stress_test_seeder.dart';
import 'package:expense_manager/app/data/datasources/local/app_database.dart';
import 'package:expense_manager/app/presentation/controllers/app_lock_controller.dart';
import 'package:expense_manager/app/presentation/controllers/auth_controller.dart';
import 'package:expense_manager/app/presentation/controllers/settings_controller.dart';
import 'package:expense_manager/app/presentation/controllers/transaction_controller.dart';
import 'package:expense_manager/app/presentation/pages/trace_logs_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/repositories/i_transaction_repository.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/sync_controller.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _exportJsonBackup() async {
    final repo = Get.find<ITransactionRepository>();
    final allTxs = await repo.getTransactionsPaginated(limit: 50000, offset: 0);

    final backupPayload = {
      'version': 1,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'transactions': allTxs
          .map(
            (t) => {
              'id': t.sync.id,
              'amount': t.amount,
              'type': t.type.name,
              'categoryId': t.categoryId,
              'accountId': t.accountId,
              'note': t.note,
              'date': t.date.toIso8601String(),
            },
          )
          .toList(),
      'categories': [],
      'accounts': [],
      'budgets': [],
      'goals': [],
      'settings': {},
    };

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/expense_manager_backup.json');
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(backupPayload),
    );
    await Share.shareXFiles([
      XFile(file.path),
    ], text: 'Expense Manager JSON Backup');
  }

  /*Future<void> _exportCsv() async {
    final repo = Get.find<ITransactionRepository>();
    final allTxs = await repo.getTransactionsPaginated(limit: 50000, offset: 0);

    final rows = <List<dynamic>>[
      ['Date', 'Type', 'Category', 'Account', 'Amount', 'Note'],
      ...allTxs.map(
        (t) => [
          t.date.toIso8601String().split('T').first,
          t.type.name,
          t.categoryId,
          t.accountId,
          t.amount,
          t.note,
        ],
      ),
    ];

    final csvString = const ListToCsvConverter().convert(rows);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/transactions_export.csv');
    await file.writeAsString(csvString);
    await Share.shareXFiles([
      XFile(file.path),
    ], text: 'Transactions CSV Export');
  }*/

  Future<void> _exportCsv() async {
    final repo = Get.find<ITransactionRepository>();
    final allTxs = await repo.getTransactionsPaginated(limit: 50000, offset: 0);

    final rows = <List<dynamic>>[
      ['Date', 'Type', 'Category', 'Account', 'Amount', 'Note'],
      ...allTxs.map(
        (t) => [
          t.date.toIso8601String().split('T').first,
          t.type.name,
          t.categoryId,
          t.accountId,
          t.amount,
          t.note,
        ],
      ),
    ];

    // If using csv ^6.0.0+, use csv.encode(rows); if older, keep ListToCsvConverter().convert(rows)
    final csvString = rows
        .map(
          (row) => row
              .map((cell) => '"${cell.toString().replaceAll('"', '""')}"')
              .join(','),
        )
        .join('\n');

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/transactions_export.csv');
    await file.writeAsString(csvString);

    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], text: 'Transactions CSV Export'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final syncCtrl = Get.find<SyncController>();
    final dashCtrl = Get.find<DashboardController>();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        /*ListTile(
          leading: const Icon(Icons.brightness_6),
          title: const Text('Theme Mode'),
          subtitle: const Text('Switch between Light, Dark, or System'),
          trailing: DropdownButton<ThemeMode>(
            value: Get.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            items: const [
              DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
              DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
              DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
            ],
            onChanged: (mode) {
              if (mode != null) Get.changeThemeMode(mode);
            },
          ),
        ),*/
        Obx(() {
          final settingsCtrl = Get.find<SettingsController>();
          return ListTile(
            leading: const Icon(Icons.brightness_6),
            title: const Text('Theme Mode'),
            subtitle: const Text('Switch between Light, Dark, or System'),
            trailing: DropdownButton<ThemeMode>(
              value: settingsCtrl.themeMode.value,
              items: const [
                DropdownMenuItem(
                  value: ThemeMode.system,
                  child: Text('System'),
                ),
                DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
                DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
              ],
              onChanged: (mode) {
                if (mode != null) {
                  settingsCtrl.updateThemeMode(mode);
                }
              },
            ),
          );
        }),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.account_balance_wallet),
          title: const Text('Monthly Budget'),
          subtitle: Obx(
            () => Text('₹${dashCtrl.monthlyBudget.value.toStringAsFixed(0)}'),
          ),
          onTap: () {
            final ctrl = TextEditingController(
              text: dashCtrl.monthlyBudget.value.toStringAsFixed(0),
            );
            Get.defaultDialog(
              title: 'Set Monthly Budget',
              content: TextField(
                controller: ctrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(prefixText: '₹ '),
              ),
              onConfirm: () {
                final val = double.tryParse(ctrl.text);
                if (val != null && val > 0) {
                  dashCtrl.monthlyBudget.value = val;
                }
                Get.back();
              },
            );
          },
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.cloud_sync),
          title: const Text('Cloud Sync Status'),
          subtitle: Obx(() => Text(syncCtrl.statusLabel)),
          trailing: FilledButton.tonal(
            onPressed: syncCtrl.syncNow,
            child: const Text('Sync Now'),
          ),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.download),
          title: const Text('Export JSON Backup'),
          subtitle: const Text('Full structured backup of local data'),
          onTap: _exportJsonBackup,
        ),
        ListTile(
          leading: const Icon(Icons.table_chart),
          title: const Text('Export CSV'),
          subtitle: const Text('Export transaction history as CSV'),
          onTap: _exportCsv,
        ),

        ListTile(
          leading: const Icon(Icons.speed, color: Colors.deepPurple),
          title: const Text('Seed 10,000 Transactions (Stress Test)'),
          subtitle: const Text(
            'Benchmarks encrypted SQLite pagination at scale',
          ),
          onTap: () async {
            final db = Get.find<AppDatabase>();
            final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
            final seeder = StressTestSeeder(db);

            final elapsedMs = await seeder.seedTransactions(
              userId: uid,
              count: 10000,
            );

            await Get.find<TransactionController>().refreshList();
            await Get.find<DashboardController>().recalculateDashboardMetrics();

            Get.snackbar(
              '10,000 Rows Seeded',
              'Inserted into SQLCipher DB in ${elapsedMs}ms',
              snackPosition: SnackPosition.BOTTOM,
            );
          },
        ),
        ListTile(
          leading: const Icon(Icons.delete_forever, color: Colors.red),
          title: const Text('Reset Local Data'),
          subtitle: const Text('Wipe all local transactions'),
          onTap: () async {
            final db = Get.find<AppDatabase>();
            final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
            await StressTestSeeder(db).clearAllLocalTransactions(uid);
            await Get.find<TransactionController>().refreshList();
            await Get.find<DashboardController>().recalculateDashboardMetrics();
            Get.snackbar(
              'Local Data Cleared',
              'All local transactions removed',
            );
          },
        ),

        ListTile(
          leading: const Icon(Icons.bug_report_outlined),
          title: const Text('System Traces & Logs'),
          subtitle: const Text(
            'Inspect sync latencies, DB queries & conflict merges',
          ),
          onTap: () => Get.to(() => const TraceLogsPage()),
        ),

        Obx(() {
          final lockCtrl = Get.find<AppLockController>();
          return Column(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.pin),
                title: const Text('App Lock (4-Digit PIN)'),
                subtitle: const Text(
                  'Require PIN before showing financial data',
                ),
                value: lockCtrl.isLockEnabled.value,
                onChanged: (enable) {
                  if (!enable) {
                    lockCtrl.removeLock();
                    return;
                  }
                  final pinCtrl = TextEditingController();
                  Get.defaultDialog(
                    title: 'Set 4-Digit PIN',
                    content: TextField(
                      controller: pinCtrl,
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      obscureText: true,
                      decoration: const InputDecoration(
                        hintText: 'Enter 4 digits',
                      ),
                    ),
                    onConfirm: () async {
                      if (pinCtrl.text.length == 4) {
                        await lockCtrl.setupPin(pinCtrl.text);
                        Get.back();
                      }
                    },
                  );
                },
              ),
              if (lockCtrl.isLockEnabled.value &&
                  lockCtrl.isBiometricsSupported.value)
                SwitchListTile(
                  secondary: const Icon(Icons.fingerprint),
                  title: const Text('Unlock with Biometrics'),
                  subtitle: const Text('Use Fingerprint or Face Unlock'),
                  value: lockCtrl.isBiometricsEnabled.value,
                  onChanged: lockCtrl.toggleBiometrics,
                ),
            ],
          );
        }),

        Obx(() {
          final authCtrl = Get.find<AuthController>();
          final email =
              authCtrl.currentUser.value?.email ?? 'Offline Guest Mode';
          return ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(email),
            subtitle: Text(
              authCtrl.currentUser.value != null
                  ? 'Cloud sync enabled'
                  : 'Sign in to sync across devices',
            ),
            trailing: TextButton(
              onPressed: authCtrl.logout,
              child: Text(
                authCtrl.currentUser.value != null ? 'Logout' : 'Sign In',
              ),
            ),
          );
        }),
      ],
    );
  }
}
