# Expense-Manager

# Expense Manager (Offline-First Flutter App)

A production-grade, Offline-First Personal Expense Management mobile application built with **Flutter**, **Clean Architecture**, **SOLID Principles**, **GetX**, **SQLCipher-Encrypted Drift (SQLite)**, and **Firebase (Auth + Offline Cloud Firestore)**.

---

## Architecture & SOLID Design

```text
┌─────────────────────────────────────────────────────────────────────────┐
│                         PRESENTATION LAYER (GetX)                       │
│  Material 3 Pages ──▶ GetxControllers (Rx) ──▶ Bindings (DI Container)  │
└───────────────────────────────────┬─────────────────────────────────────┘
                                    │ Depends ONLY on Abstractions
┌───────────────────────────────────▼─────────────────────────────────────┐
│                          DOMAIN LAYER (Pure Dart)                       │
│  Entities (SyncMetadata) ──▶ Use Cases (Conflict, Insights) ──▶ IRepos  │
└───────────────────────────────────┬─────────────────────────────────────┘
                                    │ Implemented by
┌───────────────────────────────────▼─────────────────────────────────────┐
│                            DATA & SYNC LAYER                            │
│  Repository Impl ──▶ Encrypted Drift DB (SQLCipher) ◀──▶ Sync Engine    │
│                                                              │          │
│                                              Delta Sync & Field Merge   │
│                                                              ▼          │
│                                                 Cloud Firestore (Offline)│
└─────────────────────────────────────────────────────────────────────────┘
```

### SOLID Compliance
- **Single Responsibility (SRP):** Separate Use Cases (`ResolveFieldConflictUseCase`, `CalculateSmartInsightsUseCase`), Mappers, and DAOs.
- **Open/Closed (OCP):** Extensible insight rules, chart timeframes, and JSON/CSV export handlers.
- **Liskov Substitution (LSP):** Interchangeable `INetworkInfo`, `IFirestoreRemoteDataSource`, and Guest vs. Authenticated user sessions.
- **Interface Segregation (ISP):** Focused interfaces (`ITransactionRepository`, `ISyncRepository`).
- **Dependency Inversion (DIP):** High-level controllers and use cases depend strictly on abstract interfaces wired in `InitialBinding`.

---

## Encrypted Local Database Setup (SQLCipher)
1. On first boot, `EncryptionKeyManager` generates a cryptographically secure 256-bit random key and stores it in OS Keychain / Android `EncryptedSharedPreferences` via `flutter_secure_storage`.
2. `AppDatabase.openEncrypted()` opens Drift's `NativeDatabase` with `sqlcipher_flutter_libs` and executes `PRAGMA key = '<256-bit-key>'` before any table is read or written.
3. All transaction queries use indexed columns (`idx_tx_user_date`, `idx_tx_category`, `idx_tx_account`) and `LIMIT`/`OFFSET` pagination to sustain smooth 60fps scrolling with **10,000+ rows**.

---

## Offline-First & Field-Level Conflict Resolution Strategy
- **Zero Network Blocking:** All reads/writes hit Encrypted Drift immediately. UI never awaits Firestore.
- **Delta Synchronization:** Stores `lastSyncAt` locally and queries `users/{uid}/transactions` where `updatedAt > lastSyncAt`.
- **Field-Level Conflict Resolution:**
    - Every entity stores a `fieldTimestamps` map (`{"amount": ISO8601, "note": ISO8601, ...}`).
    - If **Device A** updates `amount` and **Device B** updates `note` while offline, `ResolveFieldConflictUseCase` merges **both changes** instead of letting one record overwrite the other.
    - Last-Write-Wins (`updatedAt`) is applied **only** to individual fields modified concurrently on both devices.
- **Soft Deletion:** Deleting a synced record sets `deletedAt = now` and `syncStatus = pendingDelete` so the cloud marks it deleted and never resurrects it on future syncs.

---

## Setup & Testing Instructions

### Prerequisites
- Flutter SDK `>=3.4.0`
- Firebase project with **Authentication (Email/Password)** and **Cloud Firestore** enabled (`google-services.json` placed in `android/app/`).

### Run Locally
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

### Run Automated Tests
```bash
flutter analyze
flutter test
flutter test integration_test/offline_sync_flow_test.dart
```
