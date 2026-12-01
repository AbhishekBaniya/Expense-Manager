import 'package:equatable/equatable.dart';

import 'sync_metadata.dart';

class BudgetEntity extends Equatable {
  final SyncMetadata sync;
  final String?
  categoryId; // Null = overall monthly budget; non-null = category budget
  final double limitAmount;
  final int month; // 1-12
  final int year;

  const BudgetEntity({
    required this.sync,
    this.categoryId,
    required this.limitAmount,
    required this.month,
    required this.year,
  });

  bool get isOverallBudget => categoryId == null;

  @override
  List<Object?> get props => [sync, categoryId, limitAmount, month, year];
}
