import 'package:drift/drift.dart';

@DataClassName('TransactionModel')
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get userId => text()();
  RealColumn get amount => real()();
  DateTimeColumn get date => dateTime()();
  TextColumn get category => text().withLength(min: 1, max: 50)();
  TextColumn get notes => text().nullable()();
}

@DataClassName('BudgetModel')
class Budgets extends Table {
  TextColumn get monthIdentifier => text()(); // Format: YYYY-MM
  TextColumn get userId => text()();
  RealColumn get totalTarget => real()();

  @override
  Set<Column> get primaryKey => {monthIdentifier, userId};
}
