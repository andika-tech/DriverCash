import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:drivercash/core/utils/id_generator.dart';
import 'package:drivercash/data/database/database.dart';
import 'package:drivercash/data/models/enums.dart';
import 'package:drivercash/data/models/expense_input.dart';
import 'package:drivercash/data/repositories/expense_repository.dart';
import 'package:drivercash/data/repositories/summary_repository.dart';
import 'package:flutter_test/flutter_test.dart';

ExpenseInput contoh({
  int jumlah = 25000,
  String? platform,
  DateTime? waktu,
  ExpenseCategory kategori = ExpenseCategory.fuel,
}) {
  return ExpenseInput(
    amount: jumlah,
    category: kategori,
    spentAt: waktu ?? DateTime(2026, 12, 9, 8, 30),
    platformId: platform,
    description: 'tes',
  );
}

void main() {
  late AppDatabase db;
  late ExpenseRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = ExpenseRepository(db);
  });

  tearDown(() async => db.close());

  test('add menyimpan pengeluaran dan getById membacanya kembali', () async {
    final id = await repo.add(contoh(platform: PlatformIds.maxim));
    final e = await repo.getById(id);
    expect(e, isNotNull);
    expect(e!.amount, 25000);
    expect(e.category, ExpenseCategory.fuel);
    expect(e.platformId, 'maxim');
    expect(e.description, 'tes');
  });

  test('Pengeluaran tanpa platform tersimpan sebagai null', () async {
    final id = await repo.add(contoh());
    expect((await repo.getById(id))!.platformId, isNull);
  });

  test('update mengubah data, termasuk menghapus platform', () async {
    final id = await repo.add(contoh(platform: PlatformIds.grab));
    await repo.update(id, contoh(jumlah: 40000, kategori: ExpenseCategory.food));

    final semua = await db.select(db.expenses).get();
    expect(semua.length, 1);
    expect(semua.single.amount, 40000);
    expect(semua.single.category, ExpenseCategory.food);
    expect(semua.single.platformId, isNull);
  });

  test('watchAll mengurutkan dari yang terbaru', () async {
    await repo.add(contoh(waktu: DateTime(2026, 12, 9, 8)));
    await repo.add(contoh(waktu: DateTime(2026, 12, 9, 15)));
    await repo.add(contoh(waktu: DateTime(2026, 12, 8, 20)));

    final daftar = await repo.watchAll().first;
    expect(daftar.map((e) => e.spentAt.hour).toList(), [15, 8, 20]);
  });

  test('delete menghapus pengeluaran beserta mutasi dompet terkait', () async {
    final id = await repo.add(contoh());
    await db.into(db.walletTransactions).insert(
          WalletTransactionsCompanion.insert(
            id: newId(),
            walletType: WalletType.personalCash,
            type: WalletTxType.expense,
            amount: -25000,
            occurredAt: DateTime(2026, 12, 9, 8, 30),
            relatedExpenseId: Value(id),
          ),
        );

    await repo.delete(id);

    expect(await db.select(db.expenses).get(), isEmpty);
    expect(await db.select(db.walletTransactions).get(), isEmpty);
  });

  test('Pengeluaran mengurangi laba bersih di ringkasan Beranda', () async {
    await db.into(db.orders).insert(OrdersCompanion.insert(
          id: newId(),
          platformId: PlatformIds.maxim,
          orderedAt: DateTime(2026, 12, 9, 8),
          grossFare: 30000,
          paymentMethod: PaymentMethod.cash,
          commission: const Value(6000),
        ));
    await repo.add(contoh(jumlah: 10000, platform: PlatformIds.maxim));
    await repo.add(contoh(jumlah: 5000, kategori: ExpenseCategory.food));

    final s = await SummaryRepository(db)
        .summaryFor(DateTime(2026, 12, 9), DateTime(2026, 12, 10));
    expect(s.totalExpenses, 15000);
    expect(s.netProfit, 24000 - 15000);
  });
}