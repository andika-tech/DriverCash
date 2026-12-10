import 'package:drift/drift.dart';

import '../../core/utils/date_utils.dart';
import '../../core/utils/finance_calculator.dart';
import '../../core/utils/report_range.dart';
import '../database/database.dart';
import '../models/report_data.dart';
import 'summary_repository.dart';

class ReportRepository {
  ReportRepository(this._db);

  final AppDatabase _db;

  Future<ReportData> build(DateRange range) async {
    // Total periode memakai kalkulator yang sama dengan Beranda.
    final summary = await SummaryRepository(_db)
        .summaryFor(range.from, range.toExclusive);

    final orders = await (_db.select(_db.orders)
          ..where((o) =>
              o.orderedAt.isBiggerOrEqualValue(range.from) &
              o.orderedAt.isSmallerThanValue(range.toExclusive)))
        .get();
    final expenses = await (_db.select(_db.expenses)
          ..where((e) =>
              e.spentAt.isBiggerOrEqualValue(range.from) &
              e.spentAt.isSmallerThanValue(range.toExclusive)))
        .get();

    final jumlah = <DateTime, int>{};
    final bersih = <DateTime, int>{};
    final keluar = <DateTime, int>{};

    for (final o in orders) {
      final h = awalHari(o.orderedAt);
      jumlah[h] = (jumlah[h] ?? 0) + 1;
      bersih[h] = (bersih[h] ?? 0) +
          FinanceCalculator.netOrderIncome(
            grossFare: o.grossFare,
            commission: o.commission,
            tax: o.tax,
            bonus: o.bonus,
            tip: o.tip,
          );
    }
    for (final e in expenses) {
      final h = awalHari(e.spentAt);
      keluar[h] = (keluar[h] ?? 0) + e.amount;
    }

    final days = [
      for (final d in range.days)
        DayTotal(
          day: d,
          orders: jumlah[d] ?? 0,
          netIncome: bersih[d] ?? 0,
          expenses: keluar[d] ?? 0,
        ),
    ];
    return ReportData(summary: summary, days: days);
  }
}