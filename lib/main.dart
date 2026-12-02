import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expense_manager/app/core/themes/theme.dart';
import 'package:expense_manager/app/presentation/widgets/auth_gate.dart';
import 'package:expense_manager/firebase_options.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' as flutter;
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import 'app/core/security/encryption_key_manager.dart';
import 'app/data/datasources/local/app_database.dart';
import 'app/presentation/bindings/initial_binding.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // 2. Configure Firebase Crashlytics
  await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
    !kDebugMode,
  );

  // Catch synchronous Flutter framework errors
  FlutterError.onError = (errorDetails) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
  };

  // Catch asynchronous platform / isolate errors
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  // Activate App Check (Debug provider in debug mode, Play Integrity in release)
  await FirebaseAppCheck.instance.activate(
    androidProvider: kDebugMode
        ? AndroidProvider.debug
        : AndroidProvider.playIntegrity,
    appleProvider: kDebugMode ? AppleProvider.debug : AppleProvider.appAttest,
  );

  // Enable Firestore offline persistence
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  // Initialize encrypted local database
  final keyManager = EncryptionKeyManager();
  final encryptedDb = await AppDatabase.openEncrypted(keyManager);

  runApp(ExpenseManagerApp(database: encryptedDb));
}

/*class ExpenseManagerApp extends StatelessWidget {
  final AppDatabase database;

  const ExpenseManagerApp({super.key, required this.database});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      //debugShowCheckedModeBanner: BoolManager().getBool(Consts.debugBanner),
      debugShowCheckedModeBanner: false,
      initialBinding: InitialBinding(database: database),
      darkTheme: AppTheme.dark,
      theme: AppTheme.light,
      themeMode: flutter.ThemeMode.system,
      enableLog: true,
      useInheritedMediaQuery: true,
      smartManagement: SmartManagement.full,
      showPerformanceOverlay: false,
      textDirection: TextDirection.ltr,
      defaultGlobalState: true,
      transitionDuration: Duration.zero,
      popGesture: true,
      opaqueRoute: false,
      //getPages: AppPages.pages,
      //navigatorObservers: [NavigationTracer()],
      // Set the observer here
      //title: Strings.appName,
      //initialRoute: AppRoutes.home,
      //home: const MainNavigationShell(),
      home: const AuthGate(),
      //home: const AppLockGate(child: MainNavigationShell()),
    );
  }
}*/

class ExpenseManagerApp extends StatelessWidget {
  final AppDatabase database;

  // Optional overrides for isolated widget testing.
  final Bindings? bindingOverride;
  final Widget? homeOverride;

  const ExpenseManagerApp({
    super.key,
    required this.database,
    this.bindingOverride,
    this.homeOverride,
  });

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      initialBinding: bindingOverride ?? InitialBinding(database: database),
      darkTheme: AppTheme.dark,
      theme: AppTheme.light,
      themeMode: flutter.ThemeMode.system,
      enableLog: true,
      useInheritedMediaQuery: true,
      smartManagement: SmartManagement.full,
      showPerformanceOverlay: false,
      textDirection: TextDirection.ltr,
      defaultGlobalState: true,
      transitionDuration: Duration.zero,
      popGesture: true,
      opaqueRoute: false,
      home: homeOverride ?? const AuthGate(),
    );
  }
}
