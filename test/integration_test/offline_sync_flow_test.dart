import 'package:drift/native.dart';
import 'package:expense_manager/app/core/network/network_info.dart';
import 'package:expense_manager/app/core/utils/enums.dart';
import 'package:expense_manager/app/data/datasources/local/app_database.dart';
import 'package:expense_manager/app/data/datasources/remote/firestore_remote_datasource.dart';
import 'package:expense_manager/app/data/repositories/transaction_repository_impl.dart';
import 'package:expense_manager/app/data/sync/sync_engine.dart';
import 'package:expense_manager/app/domain/entities/sync_metadata.dart';
import 'package:expense_manager/app/domain/entities/transaction_entity.dart';
import 'package:expense_manager/app/domain/usecases/resolve_field_conflict_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFirestoreRemote extends Mock implements IFirestoreRemoteDataSource {}

class MockNetworkInfo extends Mock implements INetworkInfo {}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(
      TransactionEntity(
        sync: SyncMetadata(
          id: 'fallback',
          userId: 'u1',
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
          fieldTimestamps: const {},
        ),
        amount: 1,
        type: TransactionType.expense,
        categoryId: 'food',
        accountId: 'cash',
        date: DateTime.utc(2026),
      ),
    );
  });

  testWidgets(
    'Offline CRUD persists locally and auto-syncs when internet returns',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final mockRemote = MockFirestoreRemote();
      final mockNetwork = MockNetworkInfo();

      // Start completely OFFLINE
      when(() => mockNetwork.isConnected).thenAnswer((_) async => false);
      when(() => mockNetwork.onConnectivityChanged)
          .thenAnswer((_) => const Stream.empty());

      final syncEngine = SyncEngine(
        localDb: db,
        remoteDataSource: mockRemote,
        networkInfo: mockNetwork,
        conflictResolver: ResolveFieldConflictUseCase(),
        currentUserIdProvider: () => 'test-user',
      );

      final repo = TransactionRepositoryImpl(
        localDb: db,
        syncRepository: syncEngine,
        currentUserIdProvider: () => 'test-user',
      );

      final now = DateTime.now().toUtc();
      final offlineTx = TransactionEntity(
        sync: SyncMetadata(
          id: 'offline-tx-1',
          userId: 'test-user',
          createdAt: now,
          updatedAt: now,
          fieldTimestamps: const {},
        ),
        amount: 450,
        type: TransactionType.expense,
        categoryId: 'food',
        accountId: 'cash',
        note: 'Offline Dinner',
        date: now,
      );

      // 1. Add transaction while offline
      await repo.addTransaction(offlineTx);

      // 2. Verify saved locally with pendingCreate status
      final savedLocally = await repo.getTransactionById('offline-tx-1');
      expect(savedLocally, isNotNull);
      expect(savedLocally!.sync.syncStatus, SyncStatus.pendingCreate);

      // 3. Restore internet & trigger sync
      when(() => mockNetwork.isConnected).thenAnswer((_) async => true);
      when(
        () => mockRemote.fetchTransactionsUpdatedAfter(
          userId: 'test-user',
          lastSyncAt: any(named: 'lastSyncAt'),
        ),
      ).thenAnswer((_) async => []);
      when(() => mockRemote.upsertTransaction(any())).thenAnswer((_) async {});

      await syncEngine.triggerFullSync();

      // 4. Verify cloud received it & local status updated to synced
      verify(() => mockRemote.upsertTransaction(any())).called(1);
      final afterSync = await repo.getTransactionById('offline-tx-1');
      expect(afterSync!.sync.syncStatus, SyncStatus.synced);

      await db.close();
    },
  );
}
