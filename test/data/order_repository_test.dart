import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:drivercash/core/utils/id_generator.dart';
import 'package:drivercash/data/database/database.dart';
import 'package:drivercash/data/models/enums.dart';
import 'package:drivercash/data/models/order_input.dart';
import 'package:drivercash/data/repositories/order_repository.dart';
import 'package:flutter_test/flutter_test.dart';

OrderInput contoh({
  String platform = PlatformIds.maxim,
  DateTime? waktu,
  int kotor = 20000,
}) {
  return OrderInput(
    platformId: platform,
    orderedAt: waktu ?? DateTime(2026, 12, 9, 8, 30),
    grossFare: kotor,
    commission: 4000,
    tax: 500,
    bonus: 1000,
    tip: 2000,
    paymentMethod: PaymentMethod.cash,
    notes: 'tes',
  );
}

void main() {
  late AppDatabase db;
  late OrderRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = OrderRepository(db);
  });

  tearDown(() async => db.close());

  test('add menyimpan orderan dan getById membacanya kembali', () async {
    final id = await repo.add(contoh());
    final o = await repo.getById(id);
    expect(o, isNotNull);
    expect(o!.grossFare, 20000);
    expect(o.commission, 4000);
    expect(o.tax, 500);
    expect(o.bonus, 1000);
    expect(o.tip, 2000);
    expect(o.notes, 'tes');
    expect(o.paymentMethod, PaymentMethod.cash);
  });

  test('getById untuk ID yang tidak ada mengembalikan null', () async {
    expect(await repo.getById('tidak-ada'), isNull);
  });

  test('update mengubah data tanpa membuat baris baru', () async {
    final id = await repo.add(contoh());
    await repo.update(id, contoh(platform: PlatformIds.grab, kotor: 25000));

    final semua = await db.select(db.orders).get();
    expect(semua.length, 1);
    expect(semua.single.platformId, 'grab');
    expect(semua.single.grossFare, 25000);
  });

  test('watchAll mengurutkan dari yang terbaru', () async {
    await repo.add(contoh(waktu: DateTime(2026, 12, 9, 8)));
    await repo.add(contoh(waktu: DateTime(2026, 12, 9, 15)));
    await repo.add(contoh(waktu: DateTime(2026, 12, 8, 20)));

    final daftar = await repo.watchAll().first;
    expect(daftar.map((o) => o.orderedAt.hour).toList(), [15, 8, 20]);
  });

  test('delete menghapus orderan beserta mutasi dompet terkait', () async {
    final id = await repo.add(contoh());
    await db.into(db.walletTransactions).insert(
          WalletTransactionsCompanion.insert(
            id: newId(),
            walletType: WalletType.maximCredit,
            type: WalletTxType.orderIncome,
            amount: 18500,
            occurredAt: DateTime(2026, 12, 9, 8, 30),
            relatedOrderId: Value(id),
          ),
        );

    await repo.delete(id);

    expect(await db.select(db.orders).get(), isEmpty);
    expect(await db.select(db.walletTransactions).get(), isEmpty);
  });
}