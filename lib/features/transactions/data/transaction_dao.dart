import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/database/database_service.dart';
import '../../../core/auth/auth_provider.dart';
import 'tables.dart';

part 'transaction_dao.g.dart';

@DriftAccessor(tables: [Transactions, Budgets])
class TransactionDao extends DatabaseAccessor<AppDatabase> with _$TransactionDaoMixin {
  TransactionDao(AppDatabase db) : super(db);

  Stream<List<TransactionModel>> watchAllTransactions(String userId) {
    return (select(transactions)
          ..where((t) => t.userId.equals(userId))
          ..orderBy([(t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc)]))
        .watch();
  }

  Future<int> insertTransaction(TransactionsCompanion transaction) {
    return into(transactions).insert(transaction);
  }

  Stream<BudgetModel?> watchBudgetForMonth(String monthIdentifier, String userId) {
    return (select(budgets)..where((b) => b.monthIdentifier.equals(monthIdentifier) & b.userId.equals(userId))).watchSingleOrNull();
  }

  Future<int> insertOrUpdateBudget(BudgetsCompanion budget) {
    return into(budgets).insertOnConflictUpdate(budget);
  }

  Future<int> deleteTransaction(TransactionModel transaction) {
    return delete(transactions).delete(transaction);
  }
}

@riverpod
TransactionDao transactionDao(TransactionDaoRef ref) {
  final db = ref.watch(appDatabaseProvider);
  return TransactionDao(db);
}

@riverpod
Stream<List<TransactionModel>> transactionsStream(TransactionsStreamRef ref) {
  final auth = ref.watch(authProvider);
  final userId = auth.userProfile?['id'] ?? 'unknown';
  return ref.watch(transactionDaoProvider).watchAllTransactions(userId);
}

@riverpod
Stream<BudgetModel?> currentBudgetStream(CurrentBudgetStreamRef ref) {
  final auth = ref.watch(authProvider);
  final userId = auth.userProfile?['id'] ?? 'unknown';
  final now = DateTime.now();
  final monthIdentifier = '${now.year}-${now.month.toString().padLeft(2, '0')}';
  return ref.watch(transactionDaoProvider).watchBudgetForMonth(monthIdentifier, userId);
}
