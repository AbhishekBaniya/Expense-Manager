import 'package:equatable/equatable.dart';

import 'sync_metadata.dart';

class SavingsGoalEntity extends Equatable {
  final SyncMetadata sync;
  final String name;
  final double targetAmount;
  final double currentAmount;
  final DateTime targetDate;
  final String iconKey;

  const SavingsGoalEntity({
    required this.sync,
    required this.name,
    required this.targetAmount,
    this.currentAmount = 0.0,
    required this.targetDate,
    required this.iconKey,
  });

  double get progressPercentage =>
      targetAmount <= 0 ? 0 : (currentAmount / targetAmount).clamp(0.0, 1.0);

  @override
  List<Object?> get props => [
    sync,
    name,
    targetAmount,
    currentAmount,
    targetDate,
    iconKey,
  ];
}
