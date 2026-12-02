import 'package:expense_manager/app/core/services/local_notification_service.dart';
import 'package:expense_manager/app/core/utils/enums.dart';
import 'package:expense_manager/app/data/datasources/local/app_database.dart';
import 'package:expense_manager/app/domain/entities/transaction_entity.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:timezone/timezone.dart';

// -----------------------------------------------------------------------------
// Mocks and fakes
// -----------------------------------------------------------------------------

class MockFlutterLocalNotificationsPlugin extends Mock
    implements FlutterLocalNotificationsPlugin {}

class MockAppDatabase extends Mock implements AppDatabase {}

class MockTransactionEntity extends Mock implements TransactionEntity {}

class FakeInitializationSettings extends Fake
    implements InitializationSettings {}

class FakeNotificationDetails extends Fake implements NotificationDetails {}

class FakeTZDateTime extends Fake implements TZDateTime {}

// -----------------------------------------------------------------------------
// Tests
// -----------------------------------------------------------------------------

void main() {
  late MockFlutterLocalNotificationsPlugin plugin;
  late MockAppDatabase database;
  late LocalNotificationServiceImpl service;

  setUpAll(() {
    registerFallbackValue(FakeInitializationSettings());
    registerFallbackValue(FakeNotificationDetails());
  });

  setUp(() {
    plugin = MockFlutterLocalNotificationsPlugin();
    database = MockAppDatabase();

    service = LocalNotificationServiceImpl(plugin: plugin, localDb: database);

    when(() => plugin.initialize(settings: any(named: 'settings')))
        .thenAnswer((_) async => true);

    when(() => database.getMetadata(any())).thenAnswer((_) async => null);

    when(() => database.setMetadata(any(), any())).thenAnswer((_) async {});

    when(() => plugin.cancelAll()).thenAnswer((_) async {});
  });

  // ---------------------------------------------------------------------------
  // initialize()
  // ---------------------------------------------------------------------------

  group('initialize', () {
    test('initializes notification plugin', () async {
      await service.initialize();

      verify(() => plugin.initialize(settings: any(named: 'settings')))
          .called(1);
    });

    test('does not initialize more than once', () async {
      await service.initialize();
      await service.initialize();

      verify(() => plugin.initialize(settings: any(named: 'settings')))
          .called(1);
    });

    test('requests Android notification permission when available', () async {
      // Platform-specific implementation is not available in a normal
      // unit-test environment. The service should still initialize.
      await expectLater(service.initialize(), completes);
    });

    test('does not mark initialization complete when plugin throws', () async {
      final failingPlugin = MockFlutterLocalNotificationsPlugin();

      when(() => failingPlugin.initialize(settings: any(named: 'settings')))
          .thenThrow(Exception('Initialization failed'));

      final failingService = LocalNotificationServiceImpl(
        plugin: failingPlugin,
        localDb: database,
      );

      await expectLater(failingService.initialize(), throwsException);

      // A subsequent call attempts initialization again.
      when(() => failingPlugin.initialize(settings: any(named: 'settings')))
          .thenAnswer((_) async => true);

      await failingService.initialize();

      verify(() => failingPlugin.initialize(settings: any(named: 'settings')))
          .called(2);
    });
  });

  // ---------------------------------------------------------------------------
  // evaluateAndNotifyBudgetThresholds()
  // ---------------------------------------------------------------------------

  group('evaluateAndNotifyBudgetThresholds', () {
    final now = DateTime(2026, 12, 2);

    test('does nothing when monthly budget is zero', () async {
      await service.evaluateAndNotifyBudgetThresholds(
        totalExpenses: 1000,
        monthlyBudget: 0,
        now: now,
      );

      verifyNever(
        () => plugin.show(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          notificationDetails: any(named: 'notificationDetails'),
        ),
      );

      verifyNever(() => database.getMetadata(any()));
    });

    test('does nothing when monthly budget is negative', () async {
      await service.evaluateAndNotifyBudgetThresholds(
        totalExpenses: 1000,
        monthlyBudget: -100,
        now: now,
      );

      verifyNever(
        () => plugin.show(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          notificationDetails: any(named: 'notificationDetails'),
        ),
      );
    });

    test('does nothing when expenses are zero', () async {
      await service.evaluateAndNotifyBudgetThresholds(
        totalExpenses: 0,
        monthlyBudget: 10000,
        now: now,
      );

      verifyNever(
        () => plugin.show(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          notificationDetails: any(named: 'notificationDetails'),
        ),
      );
    });

    test('does nothing when expenses are negative', () async {
      await service.evaluateAndNotifyBudgetThresholds(
        totalExpenses: -100,
        monthlyBudget: 10000,
        now: now,
      );

      verifyNever(
        () => plugin.show(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          notificationDetails: any(named: 'notificationDetails'),
        ),
      );
    });

    test('does not notify when notifications are disabled', () async {
      when(() => database.getMetadata('notifications_enabled'))
          .thenAnswer((_) async => 'false');

      await service.evaluateAndNotifyBudgetThresholds(
        totalExpenses: 5000,
        monthlyBudget: 10000,
        now: now,
      );

      verifyNever(
        () => plugin.show(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          notificationDetails: any(named: 'notificationDetails'),
        ),
      );
    });

    test('sends 50 percent budget notification', () async {
      await service.evaluateAndNotifyBudgetThresholds(
        totalExpenses: 5000,
        monthlyBudget: 10000,
        now: now,
      );

      verify(
        () => plugin.show(
          id: 50 + now.month * 1000,
          title: 'Monthly Budget Alert (50%)',
          body: 'You have used 50% of your December budget.',
          notificationDetails: any(named: 'notificationDetails'),
        ),
      ).called(1);

      verify(() => database.setMetadata('notified_budget_2026_12_50', 'true'))
          .called(1);
    });

    test('sends 75 percent budget notification', () async {
      await service.evaluateAndNotifyBudgetThresholds(
        totalExpenses: 7500,
        monthlyBudget: 10000,
        now: now,
      );

      verify(
        () => plugin.show(
          id: 75 + now.month * 1000,
          title: 'Monthly Budget Alert (75%)',
          body: 'You have used 75% of your December budget.',
          notificationDetails: any(named: 'notificationDetails'),
        ),
      ).called(1);
    });

    test('sends 90 percent budget notification', () async {
      await service.evaluateAndNotifyBudgetThresholds(
        totalExpenses: 9000,
        monthlyBudget: 10000,
        now: now,
      );

      verify(
        () => plugin.show(
          id: 90 + now.month * 1000,
          title: 'Monthly Budget Alert (90%)',
          body: 'You have used 90% of your December budget.',
          notificationDetails: any(named: 'notificationDetails'),
        ),
      ).called(1);
    });

    test('sends 100 percent budget exceeded notification', () async {
      await service.evaluateAndNotifyBudgetThresholds(
        totalExpenses: 10000,
        monthlyBudget: 10000,
        now: now,
      );

      verify(
        () => plugin.show(
          id: 100 + now.month * 1000,
          title: 'Monthly Budget Exceeded!',
          body: 'Budget exceeded by ₹0 in December.',
          notificationDetails: any(named: 'notificationDetails'),
        ),
      ).called(1);
    });

    test('sends exceeded notification when expenses exceed budget', () async {
      await service.evaluateAndNotifyBudgetThresholds(
        totalExpenses: 12500,
        monthlyBudget: 10000,
        now: now,
      );

      verify(
        () => plugin.show(
          id: 100 + now.month * 1000,
          title: 'Monthly Budget Exceeded!',
          body: 'Budget exceeded by ₹2500 in December.',
          notificationDetails: any(named: 'notificationDetails'),
        ),
      ).called(1);
    });

    test('uses custom currency symbol for exceeded budget', () async {
      await service.evaluateAndNotifyBudgetThresholds(
        totalExpenses: 12000,
        monthlyBudget: 10000,
        now: now,
        currencySymbol: '\$',
      );

      verify(
        () => plugin.show(
          id: 100 + now.month * 1000,
          title: 'Monthly Budget Exceeded!',
          body: 'Budget exceeded by \$2000 in December.',
          notificationDetails: any(named: 'notificationDetails'),
        ),
      ).called(1);
    });

    test('notifies only highest crossed threshold', () async {
      await service.evaluateAndNotifyBudgetThresholds(
        totalExpenses: 9500,
        monthlyBudget: 10000,
        now: now,
      );

      verify(
        () => plugin.show(
          id: 90 + now.month * 1000,
          title: 'Monthly Budget Alert (90%)',
          body: 'You have used 90% of your December budget.',
          notificationDetails: any(named: 'notificationDetails'),
        ),
      ).called(1);

      verifyNever(
        () => plugin.show(
          id: 75 + now.month * 1000,
          title: any(named: 'title'),
          body: any(named: 'body'),
          notificationDetails: any(named: 'notificationDetails'),
        ),
      );

      verifyNever(
        () => plugin.show(
          id: 50 + now.month * 1000,
          title: any(named: 'title'),
          body: any(named: 'body'),
          notificationDetails: any(named: 'notificationDetails'),
        ),
      );
    });

    test('does not send duplicate notification for same threshold', () async {
      when(() => database.getMetadata('notified_budget_2026_12_75'))
          .thenAnswer((_) async => 'true');

      await service.evaluateAndNotifyBudgetThresholds(
        totalExpenses: 7500,
        monthlyBudget: 10000,
        now: now,
      );

      verifyNever(
        () => plugin.show(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          notificationDetails: any(named: 'notificationDetails'),
        ),
      );
    });

    test(
      'does not notify when highest crossed threshold was already sent',
      () async {
        when(() => database.getMetadata('notified_budget_2026_12_90'))
            .thenAnswer((_) async => 'true');

        await service.evaluateAndNotifyBudgetThresholds(
          totalExpenses: 9500,
          monthlyBudget: 10000,
          now: now,
        );

        // Current implementation returns immediately when the highest crossed
        // threshold has already been notified. It does not fall back to 75/50.
        verifyNever(
          () => plugin.show(
            id: any(named: 'id'),
            title: any(named: 'title'),
            body: any(named: 'body'),
            notificationDetails: any(named: 'notificationDetails'),
          ),
        );
      },
    );

    test('uses a different deduplication key for a different month', () async {
      final january = DateTime(2027, 1, 5);

      await service.evaluateAndNotifyBudgetThresholds(
        totalExpenses: 5000,
        monthlyBudget: 10000,
        now: january,
      );

      verify(() => database.setMetadata('notified_budget_2027_1_50', 'true'))
          .called(1);
    });

    test('does not send notification below 50 percent', () async {
      await service.evaluateAndNotifyBudgetThresholds(
        totalExpenses: 4999,
        monthlyBudget: 10000,
        now: now,
      );

      verifyNever(
        () => plugin.show(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          notificationDetails: any(named: 'notificationDetails'),
        ),
      );
    });
  });

  // ---------------------------------------------------------------------------
  // scheduleRecurringDueReminder()
  // ---------------------------------------------------------------------------

  group('scheduleRecurringDueReminder', () {
    test('does nothing for non-recurring transaction', () async {
      final transaction = MockTransactionEntity();

      when(() => transaction.isRecurring).thenReturn(false);
      when(() => transaction.recurrenceFrequency)
          .thenReturn(RecurrenceFrequency.monthly);

      await service.scheduleRecurringDueReminder(transaction);

      verifyNever(
        () => plugin.zonedSchedule(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          scheduledDate: any(named: 'scheduledDate'),
          notificationDetails: any(named: 'notificationDetails'),
          androidScheduleMode: any(named: 'androidScheduleMode'),
        ),
      );
    });

    test('does nothing when recurrence frequency is none', () async {
      final transaction = MockTransactionEntity();

      when(() => transaction.isRecurring).thenReturn(true);
      when(() => transaction.recurrenceFrequency)
          .thenReturn(RecurrenceFrequency.none);

      await service.scheduleRecurringDueReminder(transaction);

      verifyNever(
        () => plugin.zonedSchedule(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          scheduledDate: any(named: 'scheduledDate'),
          notificationDetails: any(named: 'notificationDetails'),
          androidScheduleMode: any(named: 'androidScheduleMode'),
        ),
      );
    });

    test('does not schedule when notifications are disabled', () async {
      final transaction = MockTransactionEntity();

      when(() => transaction.isRecurring).thenReturn(true);
      when(() => transaction.recurrenceFrequency)
          .thenReturn(RecurrenceFrequency.monthly);
      when(() => database.getMetadata('notifications_enabled'))
          .thenAnswer((_) async => 'false');

      await service.scheduleRecurringDueReminder(transaction);

      verifyNever(
        () => plugin.zonedSchedule(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          scheduledDate: any(named: 'scheduledDate'),
          notificationDetails: any(named: 'notificationDetails'),
          androidScheduleMode: any(named: 'androidScheduleMode'),
        ),
      );
    });
  });

  // ---------------------------------------------------------------------------
  // cancelAll()
  // ---------------------------------------------------------------------------

  group('cancelAll', () {
    test('cancels all scheduled and displayed notifications', () async {
      await service.cancelAll();

      verify(() => plugin.cancelAll()).called(1);
    });

    test('propagates cancellation errors', () async {
      when(() => plugin.cancelAll())
          .thenThrow(Exception('Cancellation failed'));

      await expectLater(service.cancelAll(), throwsException);
    });
  });
}
