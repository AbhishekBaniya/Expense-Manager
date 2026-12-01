import 'package:equatable/equatable.dart';
import 'package:expense_manager/app/core/utils/enums.dart';

class SyncMetadata extends Equatable {
  final String id;
  final String userId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, DateTime> fieldTimestamps;
  final DateTime? deletedAt;
  final SyncStatus syncStatus;

  const SyncMetadata({
    required this.id,
    required this.userId,
    required this.createdAt,
    required this.updatedAt,
    required this.fieldTimestamps,
    this.deletedAt,
    this.syncStatus = SyncStatus.pendingCreate,
  });

  bool get isDeleted => deletedAt != null;

  SyncMetadata copyWith({
    String? id,
    String? userId,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, DateTime>? fieldTimestamps,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
    SyncStatus? syncStatus,
  }) {
    return SyncMetadata(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      fieldTimestamps: fieldTimestamps ?? this.fieldTimestamps,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    createdAt,
    updatedAt,
    fieldTimestamps,
    deletedAt,
    syncStatus,
  ];
}
