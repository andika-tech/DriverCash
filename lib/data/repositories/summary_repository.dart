import 'package:drift/drift.dart';

import '../../core/utils/finance_calculator.dart';
import '../database/database.dart';
import '../models/daily_summary.dart';

class SummaryRepository {
  SummaryRepository(this._db);

  final AppDatabase _db;

  /// Ringkasan untuk rentang [dari, sampai) - batas bawah ikut, batas atas tidak.
  Future<DailySummary> summaryFor(DateTime dari, DateTime sampai) async {
    final platforms = await (_db.select(_db.platforms)
          ..orderBy([(p) => OrderingTerm.asc(p.name)]))
        .get();

    final orders = await (_db.select(_db.orders)
          ..where((o) =>
              o.orderedAt.isBiggerOrEqualValue(dari) &
              o.orderedAt.isSmallerThanValue(sampai)))
        .get();

    final expenses = await (_db.select(_db.expenses)
          ..where((e) =>
              e.spentAt.isBiggerOrEqualValue(dari) &
              e.spentAt.isSmallerThanValue(sampai)))
        .get();

    final hasil = <PlatformSummary>[];
    for (final p in platforms) {
      final po = orders.where((o) => o.platformId == p.id);
      final pe = expenses.where((e) => e.platformId == p.id);

      var gross = 0, komisi = 0, pajak = 0, bonus = 0, tip = 0, bersih = 0;
      for (final o in po) {
        gross += o.grossFare;
        komisi += o.commission;
        pajak += o.tax;
        bonus += o.bonus;
        tip += o.tip;
        bersih += FinanceCalculator.netOrderIncome(
          grossFare: o.grossFare,
          commission: o.commission,
          tax: o.tax,
          bonus: o.bonus,
          tip: o.tip,
        );
      }

      hasil.add(PlatformSummary(
        platformId: p.id,
        platformName: p.name,
        orderCount: po.length,
        grossFare: gross,
        commission: komisi,
        tax: pajak,
        bonus: bonus,
        tip: tip,
        expenses: pe.fold<int>(0, (a, e) => a + e.amount),
        netOrderIncome: bersih,
      ));
    }

    final tanpaPlatform = expenses
        .where((e) => e.platformId == null)
        .fold<int>(0, (a, e) => a + e.amount);

    return DailySummary(platforms: hasil, unassignedExpenses: tanpaPlatform);
  }
}