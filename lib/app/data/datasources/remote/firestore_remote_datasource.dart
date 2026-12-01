import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../domain/entities/transaction_entity.dart';
import '../../models/transaction_mapper.dart';

abstract interface class IFirestoreRemoteDataSource {
  Future<void> upsertTransaction(TransactionEntity transaction);
  Future<List<TransactionEntity>> fetchTransactionsUpdatedAfter({
    required String userId,
    DateTime? lastSyncAt,
  });
}

class FirestoreRemoteDataSourceImpl implements IFirestoreRemoteDataSource {
  final FirebaseFirestore _firestore;

  FirestoreRemoteDataSourceImpl(this._firestore);

  CollectionReference<Map<String, dynamic>> _userTransactionsCol(
    String userId,
  ) {
    // Enforces strict user data isolation under users/{userId}/transactions
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('transactions');
  }

  @override
  Future<void> upsertTransaction(TransactionEntity transaction) async {
    final docRef = _userTransactionsCol(transaction.sync.userId)
        .doc(transaction.sync.id);
    await docRef.set(
      TransactionMapper.toFirestore(transaction),
      SetOptions(merge: true),
    );
  }

  @override
  Future<List<TransactionEntity>> fetchTransactionsUpdatedAfter({
    required String userId,
    DateTime? lastSyncAt,
  }) async {
    Query<Map<String, dynamic>> query = _userTransactionsCol(userId);

    // Delta sync: only pull records modified after last successful sync
    if (lastSyncAt != null) {
      query = query.where(
        'updatedAt',
        isGreaterThan: Timestamp.fromDate(lastSyncAt.toUtc()),
      );
    }

    final snapshot = await query.get(const GetOptions(source: Source.server));
    return snapshot.docs
        .map((doc) => TransactionMapper.fromFirestore(doc.data()))
        .toList();
  }
}
