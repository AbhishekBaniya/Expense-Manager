import 'package:equatable/equatable.dart';
import 'package:expense_manager/app/core/utils/enums.dart';

import 'sync_metadata.dart';

class CategoryEntity extends Equatable {
  final SyncMetadata sync;
  final String name;
  final String iconKey;
  final TransactionType type;
  final int? colorHex;
  final bool isCustom;
  final bool isArchived;

  const CategoryEntity({
    required this.sync,
    required this.name,
    required this.iconKey,
    required this.type,
    this.colorHex,
    this.isCustom = false,
    this.isArchived = false,
  });

  @override
  List<Object?> get props => [
    sync,
    name,
    iconKey,
    type,
    colorHex,
    isCustom,
    isArchived,
  ];
}
