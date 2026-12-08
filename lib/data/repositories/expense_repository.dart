import 'package:drift/drift.dart';

import '../../core/utils/id_generator.dart';
import '../database/database.dart';
import '../models/expense_input.dart';
import 'wallet_repository.dart';

class ExpenseRepository {
  ExpenseRepository(this._db) : _wallet = WalletRepository(_db);

  final AppDatabase _db;
  final WalletRepository _wallet;

  /// Semua pengeluaran, yang terbaru di atas. Otomatis memperbarui saat data berubah.
  Stream<List<Expense>> watchAll() {
    return (_db.select(_db.expenses)
          ..orderBy([(e) => OrderingTerm.desc(e.spentAt)]))
        .watch();
  }

  Future<Expense?> getById(String id) {
    return (_db.select(_db.expenses)..where((e) => e.id.equals(id)))
        .getSingleOrNull();
  }

  Future<String> add(ExpenseInput input) {
    return _db.transaction(() async {
      final id = newId();
      await _db.into(_db.expenses).insert(ExpensesCompanion.insert(
            id: id,
            amount: input.amount,
            category: input.category,
            spentAt: input.spentAt,
            platformId: Value(input.platformId),
            description: Value(input.description),
          ));
      await _wallet.postExpense(expenseId: id, input: input);
      return id;
    });
  }

  Future<void> update(String id, ExpenseInput input) {
    return _db.transaction(() async {
      await (_db.update(_db.expenses)..where((e) => e.id.equals(id))).write(
        ExpensesCompanion(
          amount: Value(input.amount),
          category: Value(input.category),
          spentAt: Value(input.spentAt),
          platformId: Value(input.platformId),
          description: Value(input.description),
        ),
      );
      await _wallet.removeForExpense(id);
      await _wallet.postExpense(expenseId: id, input: input);
    });
  }

  Future<void> delete(String id) {
    return _db.transaction(() async {
      await _wallet.removeForExpense(id);
      await (_db.delete(_db.expenses)..where((e) => e.id.equals(id))).go();
    });
  }
}