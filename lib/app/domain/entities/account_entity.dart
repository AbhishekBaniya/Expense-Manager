import 'package:equatable/equatable.dart';
import 'package:expense_manager/app/core/utils/enums.dart';

import 'sync_metadata.dart';

class AccountEntity extends Equatable {
  final SyncMetadata sync;
  final String name;
  final AccountType type;
  final double initialBalance;
  final String currencyCode; // e.g. 'USD', 'INR', 'EUR'
  final double exchangeRateToBase; // Cached rate for multi-currency support

  const AccountEntity({
    required this.sync,
    required this.name,
    required this.type,
    this.initialBalance = 0.0,
    this.currencyCode = 'USD',
    this.exchangeRateToBase = 1.0,
  });

  AccountEntity copyWith({
    SyncMetadata? sync,
    String? name,
    AccountType? type,
    double? initialBalance,
    String? currencyCode,
    double? exchangeRateToBase,
  }) {
    return AccountEntity(
      sync: sync ?? this.sync,
      name: name ?? this.name,
      type: type ?? this.type,
      initialBalance: initialBalance ?? this.initialBalance,
      currencyCode: currencyCode ?? this.currencyCode,
      exchangeRateToBase: exchangeRateToBase ?? this.exchangeRateToBase,
    );
  }

  @override
  List<Object?> get props => [
    sync,
    name,
    type,
    initialBalance,
    currencyCode,
    exchangeRateToBase,
  ];
}
