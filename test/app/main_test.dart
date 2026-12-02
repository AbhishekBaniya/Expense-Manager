import 'package:expense_manager/app/data/datasources/local/app_database.dart';
import 'package:expense_manager/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mocktail/mocktail.dart';

class MockAppDatabase extends Mock implements AppDatabase {}

void main() {
  late MockAppDatabase mockDatabase;

  setUp(() {
    mockDatabase = MockAppDatabase();
  });

  tearDown(() {
    Get.reset();
  });

  Future<void> pumpExpenseManagerApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ExpenseManagerApp(
        database: mockDatabase,
        bindingOverride: BindingsBuilder(() {}),
        homeOverride: const Scaffold(body: Text('Test Home')),
      ),
    );
  }

  group('ExpenseManagerApp', () {
    testWidgets('creates GetMaterialApp successfully', (tester) async {
      await pumpExpenseManagerApp(tester);

      expect(find.byType(GetMaterialApp), findsOneWidget);
    });

    testWidgets('disables debug banner', (tester) async {
      await pumpExpenseManagerApp(tester);

      final app = tester.widget<GetMaterialApp>(find.byType(GetMaterialApp));

      expect(app.debugShowCheckedModeBanner, false);
    });

    testWidgets('uses injected home widget', (tester) async {
      await pumpExpenseManagerApp(tester);

      expect(find.text('Test Home'), findsOneWidget);
    });

    testWidgets('configures light and dark themes', (tester) async {
      await pumpExpenseManagerApp(tester);

      final app = tester.widget<GetMaterialApp>(find.byType(GetMaterialApp));

      expect(app.theme, isNotNull);
      expect(app.darkTheme, isNotNull);
      expect(app.themeMode, ThemeMode.system);
    });

    testWidgets('configures application behavior', (tester) async {
      await pumpExpenseManagerApp(tester);

      final app = tester.widget<GetMaterialApp>(find.byType(GetMaterialApp));

      expect(app.enableLog, true);
      expect(app.useInheritedMediaQuery, true);
      expect(app.smartManagement, SmartManagement.full);
      expect(app.showPerformanceOverlay, false);
      expect(app.textDirection, TextDirection.ltr);
      expect(app.defaultGlobalState, true);
      expect(app.transitionDuration, Duration.zero);
      expect(app.popGesture, true);
      expect(app.opaqueRoute, false);
    });
  });
}
