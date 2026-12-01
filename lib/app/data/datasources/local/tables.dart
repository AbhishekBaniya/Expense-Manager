import 'package:drift/drift.dart';

/// Shared sync columns mixed into all synchronized tables.
mixin SyncColumns on Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get fieldTimestampsJson =>
      text()(); // JSON map: {"amount": "2026-..."}
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get syncStatus =>
      text()(); // synced, pendingCreate, pendingUpdate, pendingDelete, failed

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_tx_user_date', columns: {#userId, #deletedAt, #date})
@TableIndex(name: 'idx_tx_category', columns: {#categoryId})
@TableIndex(name: 'idx_tx_account', columns: {#accountId})
@TableIndex(name: 'idx_tx_sync', columns: {#syncStatus})
class TransactionsTable extends Table with SyncColumns {
  RealColumn get amount => real()();
  TextColumn get type => text()(); // income | expense
  TextColumn get categoryId => text()();
  TextColumn get accountId => text()();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get date => dateTime()();
  TextColumn get attachmentPath => text().nullable()();
  BoolColumn get isRecurring => boolean().withDefault(const Constant(false))();
  TextColumn get recurrenceFrequency =>
      text().withDefault(const Constant('none'))();
}

class AccountsTable extends Table with SyncColumns {
  TextColumn get name => text()();
  TextColumn get type => text()();
  RealColumn get initialBalance => real().withDefault(const Constant(0.0))();
  TextColumn get currencyCode => text().withDefault(const Constant('INR'))();
  RealColumn get exchangeRateToBase =>
      real().withDefault(const Constant(1.0))();
}

class CategoriesTable extends Table with SyncColumns {
  TextColumn get name => text()();
  TextColumn get iconKey => text()();
  TextColumn get type => text()();
  IntColumn get colorHex => integer().nullable()();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
}

class BudgetsTable extends Table with SyncColumns {
  TextColumn get categoryId => text().nullable()();
  RealColumn get limitAmount => real()();
  IntColumn get month => integer()();
  IntColumn get year => integer()();
}

class SavingsGoalsTable extends Table with SyncColumns {
  TextColumn get name => text()();
  RealColumn get targetAmount => real()();
  RealColumn get currentAmount => real().withDefault(const Constant(0.0))();
  DateTimeColumn get targetDate => dateTime()();
  TextColumn get iconKey => text()();
}

/// Local key-value metadata store (e.g. lastSyncAt, cached exchange rates, theme).
class AppMetadataTable extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
