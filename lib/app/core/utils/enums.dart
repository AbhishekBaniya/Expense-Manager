enum LogLevel { debug, info, warn, error }

enum LogLayer {
  ui,
  controller,
  domain,
  localDb,
  syncEngine,
  firestore,
  security,
}

enum SyncStatus { synced, pendingCreate, pendingUpdate, pendingDelete, failed }

enum TransactionType { income, expense }

enum RecurrenceFrequency { none, daily, weekly, monthly, yearly }

enum AccountType { cash, bankAccount, creditCard, wallet, savingsAccount }
