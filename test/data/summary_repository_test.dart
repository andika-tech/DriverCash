import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drivercash/core/utils/id_generator.dart';
import 'package:drivercash/data/database/database.dart';
import 'package:drivercash/data/models/enums.dart';
import 'package:drivercash/data/repositories/summary_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late SummaryRepository repo;

  final hariIni = DateTime(2026, 12, 9);
  final besok = DateTime(2026, 12, 10);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = SummaryRepository(db);
  });

  tearDown(() async => db.close());

  Future<void> tambahOrder(
    String platform,
    DateTime waktu, {
    required int kotor,
    int komisi = 0,
    int pajak = 0,
    int bonus = 0,
    int tip = 0,
  }) {
    return db.into(db.orders).insert(OrdersCompanion.insert(
          id: newId(),
          platformId: platform,
          orderedAt: waktu,
          grossFare: kotor,
          paymentMethod: PaymentMethod.cash,
          commission: Value(komisi),
          tax: Value(pajak),
          bonus: Value(bonus),
          tip: Value(tip),
        ));
  }

  Future<void> tambahPengeluaran(int jumlah, DateTime waktu, {String? platform}) {
    return db.into(db.expenses).insert(ExpensesCompanion.insert(
          id: newId(),
          amount: jumlah,
          category: ExpenseCategory.fuel,
          spentAt: waktu,
          platformId: Value(platform),
        ));
  }

  test('Database kosong menghasilkan nol semua', () async {
    final s = await repo.summaryFor(hariIni, besok);
    expect(s.orderCount, 0);
    expect(s.netProfit, 0);
    expect(s.platforms.length, 2);
  });

  test('Maxim dan Grab dihitung terpisah, tidak tercampur', () async {
    await tambahOrder(PlatformIds.maxim, DateTime(2026, 12, 9, 8),
        kotor: 20000, komisi: 4000, pajak: 500, bonus: 1000, tip: 2000);
    await tambahOrder(PlatformIds.grab, DateTime(2026, 12, 9, 9),
        kotor: 15000, komisi: 3000);

    final s = await repo.summaryFor(hariIni, besok);
    final maxim = s.platforms.firstWhere((p) => p.platformId == 'maxim');
    final grab = s.platforms.firstWhere((p) => p.platformId == 'grab');

    expect(maxim.netOrderIncome, 18500);
    expect(grab.netOrderIncome, 12000);
    expect(s.netOrderIncome, 30500);
    expect(s.orderCount, 2);
    expect(s.commission, 7000);
  });

  test('Laba bersih = pendapatan bersih - semua pengeluaran', () async {
    await tambahOrder(PlatformIds.maxim, DateTime(2026, 12, 9, 8),
        kotor: 20000, komisi: 4000);
    await tambahPengeluaran(5000, DateTime(2026, 12, 9, 10),
        platform: PlatformIds.maxim);
    await tambahPengeluaran(3000, DateTime(2026, 12, 9, 11)); // tanpa platform

    final s = await repo.summaryFor(hariIni, besok);
    expect(s.totalExpenses, 8000);
    expect(s.unassignedExpenses, 3000);
    expect(s.netProfit, 16000 - 8000);
  });

  test('Data hari lain tidak ikut terhitung', () async {
    await tambahOrder(PlatformIds.maxim, DateTime(2026, 12, 8, 23, 59),
        kotor: 99999);
    await tambahOrder(PlatformIds.maxim, DateTime(2026, 12, 10, 0, 0),
        kotor: 88888);
    await tambahOrder(PlatformIds.maxim, DateTime(2026, 12, 9, 12),
        kotor: 10000);

    final s = await repo.summaryFor(hariIni, besok);
    expect(s.orderCount, 1);
    expect(s.grossFare, 10000);
  });
}