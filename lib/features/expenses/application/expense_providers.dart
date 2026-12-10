import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/database.dart';
import '../../../data/models/expense_input.dart';
import '../../../data/repositories/expense_repository.dart';
import '../../../shared/providers/database_provider.dart';
import '../../dashboard/application/dashboard_providers.dart';
import '../../reports/application/report_providers.dart';
import '../../wallet/application/wallet_providers.dart';

final expenseRepositoryProvider = Provider<ExpenseRepository>(
  (ref) => ExpenseRepository(ref.watch(databaseProvider)),
);

/// Daftar pengeluaran yang selalu mengikuti isi database.
final expensesStreamProvider = StreamProvider<List<Expense>>(
  (ref) => ref.watch(expenseRepositoryProvider).watchAll(),
);

/// Penyimpanan/penghapusan pengeluaran + memperbarui Beranda sesudahnya.
class ExpenseController {
  ExpenseController(this._ref);

  final Ref _ref;

  ExpenseRepository get _repo => _ref.read(expenseRepositoryProvider);

  Future<void> save(ExpenseInput input, {String? existingId}) async {
    if (existingId == null) {
      await _repo.add(input);
    } else {
      await _repo.update(existingId, input);
    }
    _ref.invalidate(todaySummaryProvider);
    invalidateWalletData(_ref);
    _ref.invalidate(reportProvider);
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    _ref.invalidate(todaySummaryProvider);
    invalidateWalletData(_ref);
    _ref.invalidate(reportProvider);
  }
}

final expenseControllerProvider =
    Provider<ExpenseController>((ref) => ExpenseController(ref));