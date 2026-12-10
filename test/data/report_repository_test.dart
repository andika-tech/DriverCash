import 'package:drift/native.dart';
import 'package:drivercash/core/utils/report_range.dart';
import 'package:drivercash/data/database/database.dart';
import 'package:drivercash/data/models/enums.dart';
import 'package:drivercash/data/models/expense_input.dart';
import 'package:drivercash/data/models/order_input.dart';
import 'package:drivercash/data/repositories/expense_repository.dart';
import 'package:drivercash/data/repositories/order_repository.dart';
import 'package:drivercash/data/repositories/report_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late OrderRepository orders;
  late ExpenseRepository expenses;
  late ReportRepository laporan;

  // Minggu 7 - 13 Des 2026.
  final minggu = DateRange(DateTime(2026, 12, 7), DateTime(2026, 12, 14));

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    orders = OrderRepository(db);
    expenses = ExpenseRepository(db);
    laporan = ReportRepository(db);
  });

  tearDown(() async => db.close());

  Future<void> order(String platform, DateTime waktu, int kotor, int komisi) {
    return orders.add(OrderInput(
      platformId: platform,
      orderedAt: waktu,
      grossFare: kotor,
      commission: komisi,
      paymentMethod: PaymentMethod.cash,
    ));
  }

  test('Jumlah laba per hari sama dengan laba total periode', () async {
    await order(PlatformIds.maxim, DateTime(2026, 12, 8, 10), 20000, 4000); // 16.000
    await order(PlatformIds.grab, DateTime(2026, 12, 9, 11), 15000, 3000); // 12.000
    await expenses.add(ExpenseInput(
      amount: 5000,
      category: ExpenseCategory.fuel,
      spentAt: DateTime(2026, 12, 9, 12),
    ));

    final d = await laporan.build(minggu);

    expect(d.days.length, 7);
    expect(d.summary.netProfit, 23000);
    expect(d.days.fold<int>(0, (a, h) => a + h.profit), d.summary.netProfit);
    expect(d.days[1].profit, 16000); // 8 Des
    expect(d.days[2].profit, 7000); // 9 Des: 12.000 - 5.000
    expect(d.activeDays, 2);
    expect(d.averageProfitPerActiveDay, 11500);
  });

  test('Data di luar rentang tidak ikut terhitung', () async {
    await order(PlatformIds.maxim, DateTime(2026, 12, 6, 23, 59), 99999, 0);
    await order(PlatformIds.maxim, DateTime(2026, 12, 14, 0, 0), 88888, 0);
    await order(PlatformIds.maxim, DateTime(2026, 12, 10, 9), 10000, 0);

    final d = await laporan.build(minggu);
    expect(d.summary.orderCount, 1);
    expect(d.summary.grossFare, 10000);
  });
}