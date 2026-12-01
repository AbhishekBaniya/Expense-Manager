import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:expense_manager/app/core/utils/enums.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';
import 'package:sqlite3/open.dart';

import '../../../core/security/encryption_key_manager.dart';
import '../../../domain/repositories/i_transaction_repository.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    TransactionsTable,
    AccountsTable,
    CategoriesTable,
    BudgetsTable,
    SavingsGoalsTable,
    AppMetadataTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  /// Opens the SQLCipher-encrypted SQLite database using the 256-bit key
  /// stored in OS Keychain / Android EncryptedSharedPreferences.
  static Future<AppDatabase> openEncrypted(
    EncryptionKeyManager keyManager, {
    String dbName = 'expense_manager_encrypted.db',
  }) async {
    final encryptionKey = await keyManager.getOrCreateDatabaseKey();

    /*if (Platform.isAndroid) {
      open.overrideFor(OperatingSystem.android, openCipherOnAndroid);
    }*/

    final executor = LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, dbName));

      return NativeDatabase.createInBackground(
        file,
        isolateSetup: () {
          if (Platform.isAndroid) {
            open.overrideFor(OperatingSystem.android, openCipherOnAndroid);
          }
        },
        setup: (rawDb) {
          // Escape single quotes if any and apply SQLCipher encryption key
          final escapedKey = encryptionKey.replaceAll("'", "''");
          rawDb.execute("PRAGMA key = '$escapedKey';");
          rawDb.execute('PRAGMA cipher_compatibility = 4;');
          rawDb.execute('PRAGMA foreign_keys = ON;');
        },
      );
    });

    return AppDatabase(executor);
  }

  // ===========================================================================
  // TRANSACTION QUERIES (Paginated & Indexed for 10,000+ rows)
  // ===========================================================================

  Future<List<TransactionsTableData>> queryTransactionsPaginated({
    required String userId,
    required int limit,
    required int offset,
    TransactionFilter? filter,
  }) {
    final query = select(transactionsTable)
      ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull());

    if (filter != null) {
      if (filter.type != null) {
        query.where((t) => t.type.equals(filter.type!.name));
      }
      if (filter.categoryId != null) {
        query.where((t) => t.categoryId.equals(filter.categoryId!));
      }
      if (filter.accountId != null) {
        query.where((t) => t.accountId.equals(filter.accountId!));
      }
      if (filter.startDate != null) {
        query.where((t) => t.date.isBiggerOrEqualValue(filter.startDate!));
      }
      if (filter.endDate != null) {
        query.where((t) => t.date.isSmallerOrEqualValue(filter.endDate!));
      }
      if (filter.minAmount != null) {
        query.where((t) => t.amount.isBiggerOrEqualValue(filter.minAmount!));
      }
      if (filter.maxAmount != null) {
        query.where((t) => t.amount.isSmallerOrEqualValue(filter.maxAmount!));
      }
      if (filter.searchQuery != null && filter.searchQuery!.trim().isNotEmpty) {
        final q = '%${filter.searchQuery!.trim()}%';
        query.where((t) => t.note.like(q) | t.amount.cast<String>().like(q));
      }
    }

    query
      ..orderBy([(t) => OrderingTerm.desc(t.date)])
      ..limit(limit, offset: offset);

    return query.get();
  }

  Stream<List<TransactionsTableData>> watchRecentTransactions({
    required String userId,
    int limit = 10,
  }) {
    return (select(transactionsTable)
          ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.date)])
          ..limit(limit))
        .watch();
  }

  Future<TransactionsTableData?> getTransactionById(String id) {
    return (select(
      transactionsTable,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> upsertTransaction(TransactionsTableCompanion entry) {
    return into(transactionsTable).insertOnConflictUpdate(entry);
  }

  Future<void> hardDeleteTransaction(String id) {
    return (delete(transactionsTable)..where((t) => t.id.equals(id))).go();
  }

  Future<List<TransactionsTableData>> getPendingTransactions(String userId) {
    return (select(transactionsTable)..where(
          (t) =>
              t.userId.equals(userId) &
              t.syncStatus.isNotValue(SyncStatus.synced.name),
        ))
        .get();
  }

  Stream<int> watchPendingOperationsCount(String userId) {
    final countExp = transactionsTable.id.count();
    final query = selectOnly(transactionsTable)
      ..addColumns([countExp])
      ..where(
        transactionsTable.userId.equals(userId) &
            transactionsTable.syncStatus.isNotValue(SyncStatus.synced.name),
      );

    return query.watchSingle().map((row) => row.read(countExp) ?? 0);
  }

  // ===========================================================================
  // METADATA (lastSyncAt, settings)
  // ===========================================================================

  Future<String?> getMetadata(String key) async {
    final row = await (select(
      appMetadataTable,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> setMetadata(String key, String value) {
    return into(appMetadataTable).insertOnConflictUpdate(
      AppMetadataTableCompanion.insert(key: key, value: value),
    );
  }
}
