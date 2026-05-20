// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_dao.dart';

// ignore_for_file: type=lint
mixin _$TransactionDaoMixin on DatabaseAccessor<AppDatabase> {
  $TransactionsTable get transactions => attachedDatabase.transactions;
  $BudgetsTable get budgets => attachedDatabase.budgets;
}

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$transactionDaoHash() => r'72578db440a6d9402ed6ca405bff1ac1c55be07c';

/// See also [transactionDao].
@ProviderFor(transactionDao)
final transactionDaoProvider = AutoDisposeProvider<TransactionDao>.internal(
  transactionDao,
  name: r'transactionDaoProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$transactionDaoHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TransactionDaoRef = AutoDisposeProviderRef<TransactionDao>;
String _$transactionsStreamHash() =>
    r'3df762e46127c989b37b15d4a6ef26d0f6c05b92';

/// See also [transactionsStream].
@ProviderFor(transactionsStream)
final transactionsStreamProvider =
    AutoDisposeStreamProvider<List<TransactionModel>>.internal(
      transactionsStream,
      name: r'transactionsStreamProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$transactionsStreamHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TransactionsStreamRef =
    AutoDisposeStreamProviderRef<List<TransactionModel>>;
String _$currentBudgetStreamHash() =>
    r'5da9771b5bccc601dec0169fd494e5ccfc3b71dc';

/// See also [currentBudgetStream].
@ProviderFor(currentBudgetStream)
final currentBudgetStreamProvider =
    AutoDisposeStreamProvider<BudgetModel?>.internal(
      currentBudgetStream,
      name: r'currentBudgetStreamProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$currentBudgetStreamHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CurrentBudgetStreamRef = AutoDisposeStreamProviderRef<BudgetModel?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
