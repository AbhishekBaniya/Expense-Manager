import 'package:expense_manager/app/core/utils/enums.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../data/datasources/local/app_database.dart';
import '../../domain/entities/transaction_entity.dart';

abstract interface class ILocalNotificationService {
  Future<void> initialize();

  /// Fires once per threshold (50%, 75%, 90%, 100%+) per month without spam.
  Future<void> evaluateAndNotifyBudgetThresholds({
    required double totalExpenses,
    required double monthlyBudget,
    required DateTime now,
    String currencySymbol = '₹',
  });

  /// Schedules a reminder 1 day before a recurring bill/subscription is due.
  Future<void> scheduleRecurringDueReminder(TransactionEntity recurringTx);

  Future<void> cancelAll();
}

class LocalNotificationServiceImpl implements ILocalNotificationService {
  final FlutterLocalNotificationsPlugin _plugin;
  final AppDatabase _localDb;
  bool _isInitialized = false;

  static const _budgetChannelId = 'budget_alerts_channel';
  static const _dueChannelId = 'recurring_due_channel';

  LocalNotificationServiceImpl({
    FlutterLocalNotificationsPlugin? plugin,
    required AppDatabase localDb,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _localDb = localDb;

  @override
  Future<void> initialize() async {
    if (_isInitialized) return;

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
    );

    // Request Android 13+ runtime notification permission
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    _isInitialized = true;
  }

  @override
  Future<void> evaluateAndNotifyBudgetThresholds({
    required double totalExpenses,
    required double monthlyBudget,
    required DateTime now,
    String currencySymbol = '₹',
  }) async {
    if (monthlyBudget <= 0 || totalExpenses <= 0) return;
    await initialize();

    // Check if user disabled notifications in Settings
    final enabledFlag = await _localDb.getMetadata('notifications_enabled');
    if (enabledFlag == 'false') return;

    final usedPct = (totalExpenses / monthlyBudget) * 100;
    final monthName = DateFormat.MMMM().format(now);
    final monthKey = '${now.year}_${now.month}';

    // Evaluate highest crossed threshold first (100 -> 90 -> 75 -> 50)
    //final thresholds =;
    final thresholds = <int>[100, 90, 75, 50];
    for (final threshold in thresholds) {
      if (usedPct >= threshold) {
        final dedupKey = 'notified_budget_${monthKey}_$threshold';
        final alreadySent = await _localDb.getMetadata(dedupKey);
        if (alreadySent == 'true') return; // Prevent duplicate spam

        final title = threshold >= 100
            ? 'Monthly Budget Exceeded!'
            : 'Monthly Budget Alert ($threshold%)';

        final body = threshold >= 100
            ? 'Budget exceeded by $currencySymbol${(totalExpenses - monthlyBudget).toStringAsFixed(0)} in $monthName.'
            : 'You have used $threshold% of your $monthName budget.';

        await _plugin.show(
          id: threshold + now.month * 1000,
          title: title,
          body: body,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              _budgetChannelId,
              'Budget Alerts',
              channelDescription:
                  'Alerts when spending crosses 50%, 75%, 90%, or 100%',
              importance: Importance.high,
              priority: Priority.high,
            ),
            iOS: DarwinNotificationDetails(),
          ),
        );

        await _localDb.setMetadata(dedupKey, 'true');
        break; // Only fire the highest newly crossed threshold
      }
    }
  }

  @override
  Future<void> scheduleRecurringDueReminder(
    TransactionEntity recurringTx,
  ) async {
    if (!recurringTx.isRecurring ||
        recurringTx.recurrenceFrequency == RecurrenceFrequency.none) {
      return;
    }

    await initialize();
    final enabledFlag = await _localDb.getMetadata('notifications_enabled');
    if (enabledFlag == 'false') return;

    final nextDueDate = _computeNextDueDate(
      recurringTx.date,
      recurringTx.recurrenceFrequency,
    );

    // Remind 24 hours before due date at 9:00 AM local time
    final reminderTime = tz.TZDateTime(
      tz.local,
      nextDueDate.year,
      nextDueDate.month,
      nextDueDate.day,
      9,
      0,
    ).subtract(const Duration(days: 1));

    if (reminderTime.isBefore(tz.TZDateTime.now(tz.local))) return;

    final label = recurringTx.note.isNotEmpty
        ? recurringTx.note
        : recurringTx.categoryId;

    await _plugin.zonedSchedule(
      id: recurringTx.sync.id.hashCode & 0x7FFFFFFF,
      title: 'Upcoming Payment Reminder',
      body:
          'Your $label (₹${recurringTx.amount.toStringAsFixed(0)}) is due tomorrow.',
      scheduledDate: reminderTime,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _dueChannelId,
          'Recurring Bill Reminders',
          channelDescription:
              'Reminders 1 day before recurring payments are due',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  DateTime _computeNextDueDate(DateTime base, RecurrenceFrequency freq) {
    final now = DateTime.now();
    var candidate = base;
    while (!candidate.isAfter(now)) {
      candidate = switch (freq) {
        RecurrenceFrequency.daily => candidate.add(const Duration(days: 1)),
        RecurrenceFrequency.weekly => candidate.add(const Duration(days: 7)),
        RecurrenceFrequency.monthly => DateTime(
          candidate.year,
          candidate.month + 1,
          candidate.day,
        ),
        RecurrenceFrequency.yearly => DateTime(
          candidate.year + 1,
          candidate.month,
          candidate.day,
        ),
        RecurrenceFrequency.none => candidate,
      };
    }
    return candidate;
  }

  @override
  Future<void> cancelAll() => _plugin.cancelAll();
}
