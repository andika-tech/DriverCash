import 'package:drift/native.dart';
import 'package:drivercash/data/database/database.dart';
import 'package:drivercash/data/models/enums.dart';
import 'package:drivercash/data/models/expense_input.dart';
import 'package:drivercash/data/models/order_input.dart';
import 'package:drivercash/data/repositories/expense_repository.dart';
import 'package:drivercash/data/repositories/order_repository.dart';
import 'package:drivercash/data/repositories/settings_repository.dart';
import 'package:drivercash/data/repositories/wallet_repository.dart';
import 'package:flutter_test/flutter_test.dart';

OrderInput contohOrder({int kotor = 20000}) => OrderInput(
      platformId: PlatformIds.maxim,
      orderedAt: DateTime(2026, 12, 9, 8),
      grossFare: kotor,
      commission: 4000,
      tax: 500,
      bonus: 1000,
      tip: 2000,
      paymentMethod: PaymentMethod.cash,
    );

ExpenseInput contohPengeluaran(int jumlah) => ExpenseInput(
      amount: jumlah,
      category: ExpenseCategory.fuel,
      spentAt: DateTime(2026, 12, 9, 9),
    );

void main() {
  late AppDatabase db;
  late OrderRepository orders;
  late ExpenseRepository expenses;
  late WalletRepository wallet;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    orders = OrderRepository(db);
    expenses = ExpenseRepository(db);
    wallet = WalletRepository(db);
  });

  tearDown(() async => db.close());

  test('Order tunai menambah tunai dan memotong saldo Maxim', () async {
    await orders.add(contohOrder());
    final s = await wallet.balances();
    expect(s[WalletType.cashOnHand], 22000);
    expect(s[WalletType.maximCredit], -3500);
    expect(s[WalletType.grabDriver], 0);
  });

  test('Saklar dimatikan: komisi tunai dipotong dari tunai', () async {
    await SettingsRepository(db)
        .setBool(SettingsRepository.cashCommissionKey('maxim'), false);
    await orders.add(contohOrder());
    final s = await wallet.balances();
    expect(s[WalletType.cashOnHand], 17500);
    expect(s[WalletType.maximCredit], 1000);
  });

  test('Mengubah orderan membuat ulang mutasi, tidak dobel', () async {
    final id = await orders.add(contohOrder());
    await orders.update(id, contohOrder(kotor: 30000));
    final s = await wallet.balances();
    expect(s[WalletType.cashOnHand], 32000);
    expect(s[WalletType.maximCredit], -3500);
  });

  test('Menghapus orderan mengembalikan saldo ke nol', () async {
    final id = await orders.add(contohOrder());
    await orders.delete(id);
    final s = await wallet.balances();
    expect(s.values.every((v) => v == 0), isTrue);
  });

  test('Pengeluaran mengurangi tunai, hapus mengembalikan', () async {
    final id = await expenses.add(contohPengeluaran(5000));
    expect((await wallet.balances())[WalletType.cashOnHand], -5000);
    await expenses.delete(id);
    expect((await wallet.balances())[WalletType.cashOnHand], 0);
  });

  test('Saldo awal dan rekonsiliasi: riwayat bertambah, selisih dicatat', () async {
    final selisihAwal = await wallet.setBalance(
      walletType: WalletType.maximCredit,
      platformId: PlatformIds.maxim,
      actual: 50000,
      kind: SnapshotKind.starting,
    );
    expect(selisihAwal, 50000);
    expect(await wallet.balanceOf(WalletType.maximCredit), 50000);

    await orders.add(contohOrder()); // Maxim -3.500 => 46.500
    expect(await wallet.balanceOf(WalletType.maximCredit), 46500);

    final selisih = await wallet.setBalance(
      walletType: WalletType.maximCredit,
      platformId: PlatformIds.maxim,
      actual: 46000,
      kind: SnapshotKind.reconciliation,
    );
    expect(selisih, -500);
    expect(await wallet.balanceOf(WalletType.maximCredit), 46000);

    final snapshot = await db.select(db.balanceSnapshots).get();
    expect(snapshot.length, 2); // dua baris riwayat, tidak ada yang ditimpa
    expect(snapshot.first.kind, SnapshotKind.starting);
    expect(snapshot.first.amount, 50000);
  });
}