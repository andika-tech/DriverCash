import 'dart:convert';

import 'package:drift/native.dart';
import 'package:drivercash/data/backup/backup_service.dart';
import 'package:drivercash/data/database/database.dart';
import 'package:drivercash/data/models/enums.dart';
import 'package:drivercash/data/models/expense_input.dart';
import 'package:drivercash/data/models/order_input.dart';
import 'package:drivercash/data/repositories/expense_repository.dart';
import 'package:drivercash/data/repositories/order_repository.dart';
import 'package:drivercash/data/repositories/settings_repository.dart';
import 'package:drivercash/data/repositories/wallet_repository.dart';
import 'package:flutter_test/flutter_test.dart';

OrderInput contohOrder({DateTime? waktu}) => OrderInput(
      platformId: PlatformIds.maxim,
      orderedAt: waktu ?? DateTime(2026, 12, 9, 8),
      grossFare: 20000,
      commission: 4000,
      tax: 500,
      bonus: 1000,
      tip: 2000,
      paymentMethod: PaymentMethod.cash,
      notes: 'tes backup',
    );

void main() {
  late AppDatabase sumber;
  late AppDatabase tujuan;

  setUp(() {
    sumber = AppDatabase(NativeDatabase.memory());
    tujuan = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await sumber.close();
    await tujuan.close();
  });

  Future<void> isiSumber() async {
    await WalletRepository(sumber).setBalance(
      walletType: WalletType.maximCredit,
      platformId: PlatformIds.maxim,
      actual: 50000,
      kind: SnapshotKind.starting,
    );
    await OrderRepository(sumber).add(contohOrder());
    await ExpenseRepository(sumber).add(ExpenseInput(
      amount: 15000,
      category: ExpenseCategory.fuel,
      spentAt: DateTime(2026, 12, 9, 9),
      platformId: PlatformIds.maxim,
      description: 'Pertalite',
    ));
    await SettingsRepository(sumber)
        .setBool(SettingsRepository.cashCommissionKey('grab'), false);
  }

  test('Backup lalu restore ke database baru: data dan saldo sama', () async {
    await isiSumber();
    final json = await BackupService(sumber).exportJson();

    final ringkasan = await BackupService(tujuan).restore(json);
    expect(ringkasan.orders, 1);
    expect(ringkasan.expenses, 1);

    final o1 = await sumber.select(sumber.orders).getSingle();
    final o2 = await tujuan.select(tujuan.orders).getSingle();
    expect(o2.id, o1.id);
    expect(o2.grossFare, 20000);
    expect(o2.commission, 4000);
    expect(o2.paymentMethod, PaymentMethod.cash);
    expect(o2.orderedAt, o1.orderedAt);
    expect(o2.notes, 'tes backup');

    final e2 = await tujuan.select(tujuan.expenses).getSingle();
    expect(e2.amount, 15000);
    expect(e2.description, 'Pertalite');

    expect(await WalletRepository(tujuan).balances(),
        await WalletRepository(sumber).balances());
    expect((await tujuan.select(tujuan.balanceSnapshots).get()).length, 1);
    expect(
      await SettingsRepository(tujuan)
          .getBool(SettingsRepository.cashCommissionKey('grab'), defaultValue: true),
      false,
    );
  });

  test('Restore MENGGANTI data yang ada, bukan menambah', () async {
    await isiSumber();
    final json = await BackupService(sumber).exportJson();

    final repo = OrderRepository(tujuan);
    await repo.add(contohOrder(waktu: DateTime(2026, 12, 1, 7)));
    await repo.add(contohOrder(waktu: DateTime(2026, 12, 2, 7)));

    await BackupService(tujuan).restore(json);

    final semua = await tujuan.select(tujuan.orders).get();
    expect(semua.length, 1);
    expect(semua.single.id, (await sumber.select(sumber.orders).getSingle()).id);
    expect(await WalletRepository(tujuan).balances(),
        await WalletRepository(sumber).balances());
  });

  test('File yang bukan JSON ditolak', () {
    expect(() => BackupService(tujuan).inspect('ini bukan json'),
        throwsA(isA<BackupException>()));
  });

  test('File JSON yang bukan backup DriverCash ditolak', () {
    expect(
      () => BackupService(tujuan)
          .inspect('{"app":"Lain","formatVersion":1,"tables":{}}'),
      throwsA(isA<BackupException>()),
    );
  });

  test('Backup dari versi aplikasi yang lebih baru ditolak', () {
    expect(
      () => BackupService(tujuan)
          .inspect('{"app":"DriverCash","formatVersion":99,"tables":{}}'),
      throwsA(isA<BackupException>()),
    );
  });

  test('Restore yang gagal membatalkan semuanya: data lama tetap utuh', () async {
    await isiSumber();
    final rusak = jsonDecode(await BackupService(sumber).exportJson())
        as Map<String, dynamic>;
    final daftar = (rusak['tables'] as Map<String, dynamic>)['orders'] as List;
    (daftar.first as Map<String, dynamic>)['platformId'] = 'platform-palsu';

    final repo = OrderRepository(tujuan);
    final idLama = await repo.add(contohOrder(waktu: DateTime(2026, 12, 1, 7)));

    await expectLater(
      BackupService(tujuan).restore(jsonEncode(rusak)),
      throwsA(anything),
    );

    final semua = await tujuan.select(tujuan.orders).get();
    expect(semua.length, 1);
    expect(semua.single.id, idLama);
    expect((await WalletRepository(tujuan).balances())[WalletType.cashOnHand], 22000);
  });
}