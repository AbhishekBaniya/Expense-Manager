/*
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:expense_manager/app/core/security/app_lock_service.dart';
import 'package:expense_manager/app/core/services/local_notification_service.dart';
import 'package:expense_manager/app/presentation/controllers/app_lock_controller.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../core/network/network_info.dart';
import '../../data/datasources/local/app_database.dart';
import '../../data/datasources/remote/firestore_remote_datasource.dart';
import '../../data/repositories/transaction_repository_impl.dart';
import '../../data/sync/sync_engine.dart';
import '../../domain/repositories/i_sync_repository.dart';
import '../../domain/repositories/i_transaction_repository.dart';
import '../../domain/usecases/calculate_smart_insights_usecase.dart';
import '../../domain/usecases/resolve_field_conflict_usecase.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/sync_controller.dart';
import '../controllers/transaction_controller.dart';

class InitialBinding extends Bindings {
  final AppDatabase database;

  InitialBinding({required this.database});

  final authCtrl = Get.put(AuthController(), permanent: true);
  String _getCurrentUserId() => authCtrl.activeUserId;
  String _getCurrentUserId() {
    // Supports authenticated Firebase user OR offline Guest mode
    return FirebaseAuth.instance.currentUser?.uid ?? 'guest';
  }

  @override
  void dependencies() {
    // Core & Infrastructure
    Get.put<AppDatabase>(database, permanent: true);
    Get.put<INetworkInfo>(NetworkInfoImpl(Connectivity()), permanent: true);

    // Domain Pure Use Cases
    Get.lazyPut(() => ResolveFieldConflictUseCase(), fenix: true);
    Get.lazyPut(() => CalculateSmartInsightsUseCase(), fenix: true);

    // Remote Data Source
    Get.put<IFirestoreRemoteDataSource>(
      FirestoreRemoteDataSourceImpl(FirebaseFirestore.instance),
      permanent: true,
    );

    // Sync Engine (ISyncRepository)
    Get.put<ISyncRepository>(
      SyncEngine(
        localDb: Get.find<AppDatabase>(),
        remoteDataSource: Get.find<IFirestoreRemoteDataSource>(),
        networkInfo: Get.find<INetworkInfo>(),
        conflictResolver: Get.find<ResolveFieldConflictUseCase>(),
        currentUserIdProvider: _getCurrentUserId,
      ),
      permanent: true,
    );

    // Offline-First Repositories
    Get.put<ITransactionRepository>(
      TransactionRepositoryImpl(
        localDb: Get.find<AppDatabase>(),
        syncRepository: Get.find<ISyncRepository>(),
        currentUserIdProvider: _getCurrentUserId,
      ),
      permanent: true,
    );

    // Presentation Controllers
    Get.put(SyncController(Get.find<ISyncRepository>()), permanent: true);
    Get.put(
      TransactionController(
        transactionRepo: Get.find<ITransactionRepository>(),
        currentUserIdProvider: _getCurrentUserId,
      ),
      permanent: true,
    );
    Get.put(
      DashboardController(
        transactionRepo: Get.find<ITransactionRepository>(),
        insightsUseCase: Get.find<CalculateSmartInsightsUseCase>(),
      ),
      permanent: true,
    );

    Get.put<IAppLockService>(AppLockServiceImpl(), permanent: true);
    Get.put(AppLockController(Get.find<IAppLockService>()), permanent: true);

    Get.put<ILocalNotificationService>(
      LocalNotificationServiceImpl(localDb: Get.find<AppDatabase>()),
      permanent: true,
    );
  }
}
*/

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:expense_manager/app/core/security/app_lock_service.dart';
import 'package:expense_manager/app/core/services/local_notification_service.dart';
import 'package:expense_manager/app/core/utils/app_logger.dart';
import 'package:expense_manager/app/presentation/controllers/app_lock_controller.dart';
import 'package:expense_manager/app/presentation/controllers/auth_controller.dart';
import 'package:expense_manager/app/presentation/controllers/settings_controller.dart';
import 'package:get/get.dart';

import '../../core/network/network_info.dart';
import '../../data/datasources/local/app_database.dart';
import '../../data/datasources/remote/firestore_remote_datasource.dart';
import '../../data/repositories/transaction_repository_impl.dart';
import '../../data/sync/sync_engine.dart';
import '../../domain/repositories/i_sync_repository.dart';
import '../../domain/repositories/i_transaction_repository.dart';
import '../../domain/usecases/calculate_smart_insights_usecase.dart';
import '../../domain/usecases/resolve_field_conflict_usecase.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/sync_controller.dart';
import '../controllers/transaction_controller.dart';

class InitialBinding extends Bindings {
  final AppDatabase database;

  InitialBinding({required this.database});

  String _getCurrentUserId() => Get.find<AuthController>().activeUserId;

  @override
  void dependencies() {
    Get.put<IAppLogger>(AppLoggerImpl(), permanent: true);
    // 1. Auth Controller (must be registered first so activeUserId is always ready)
    Get.put<AuthController>(AuthController(), permanent: true);

    // 2. Core & Infrastructure
    Get.put<AppDatabase>(database, permanent: true);
    Get.put<INetworkInfo>(NetworkInfoImpl(Connectivity()), permanent: true);

    // 3. Domain Pure Use Cases
    Get.lazyPut(() => ResolveFieldConflictUseCase(), fenix: true);
    Get.lazyPut(() => CalculateSmartInsightsUseCase(), fenix: true);

    // 4. Remote Data Source
    Get.put<IFirestoreRemoteDataSource>(
      FirestoreRemoteDataSourceImpl(FirebaseFirestore.instance),
      permanent: true,
    );

    // 5. Sync Engine (ISyncRepository)
    Get.put<ISyncRepository>(
      SyncEngine(
        localDb: Get.find<AppDatabase>(),
        remoteDataSource: Get.find<IFirestoreRemoteDataSource>(),
        networkInfo: Get.find<INetworkInfo>(),
        conflictResolver: Get.find<ResolveFieldConflictUseCase>(),
        currentUserIdProvider: _getCurrentUserId,
      ),
      permanent: true,
    );

    // 6. Offline-First Repositories
    Get.put<ITransactionRepository>(
      TransactionRepositoryImpl(
        localDb: Get.find<AppDatabase>(),
        syncRepository: Get.find<ISyncRepository>(),
        currentUserIdProvider: _getCurrentUserId,
      ),
      permanent: true,
    );

    // 7. Presentation Controllers & Security/Notification Services
    Get.put(SyncController(Get.find<ISyncRepository>()), permanent: true);
    Get.put(
      TransactionController(
        transactionRepo: Get.find<ITransactionRepository>(),
        currentUserIdProvider: _getCurrentUserId,
      ),
      permanent: true,
    );
    Get.put(
      DashboardController(
        transactionRepo: Get.find<ITransactionRepository>(),
        insightsUseCase: Get.find<CalculateSmartInsightsUseCase>(),
      ),
      permanent: true,
    );

    Get.put<IAppLockService>(AppLockServiceImpl(), permanent: true);
    Get.put(AppLockController(Get.find<IAppLockService>()), permanent: true);

    Get.put<ILocalNotificationService>(
      LocalNotificationServiceImpl(localDb: Get.find<AppDatabase>()),
      permanent: true,
    );

    Get.put<SettingsController>(
      SettingsController(Get.find<AppDatabase>()),
      permanent: true,
    );
  }
}
