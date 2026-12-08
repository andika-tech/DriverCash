import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:drivercash/core/utils/id_generator.dart';
import 'package:drivercash/data/database/database.dart';
import 'package:drivercash/data/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('Maxim dan Grab terisi otomatis', () async {
    final rows = await db.select(db.platforms).get();
    expect(rows.map((r) => r.id), containsAll(['maxim', 'grab']));
    expect(rows.length, 2);
  });

  test('Orderan tersimpan dengan angka bulat', () async {
    final id = newId();
    await db.into(db.orders).insert(OrdersCompanion.insert(
          id: id,
          platformId: PlatformIds.maxim,
          orderedAt: DateTime(2026, 12, 9, 8, 30),
          grossFare: 18000,
          paymentMethod: PaymentMethod.cash,
          commission: const Value(3600),
          tax: const Value(400),
        ));

    final order = await (db.select(db.orders)..where((o) => o.id.equals(id)))
        .getSingle();
    expect(order.grossFare, 18000);
    expect(order.commission, 3600);
    expect(order.tax, 400);
    expect(order.bonus, 0);
    expect(order.tip, 0);
    expect(order.paymentMethod, PaymentMethod.cash);
  });

  test('Orderan ke platform yang tidak ada ditolak', () async {
    await expectLater(
      db.into(db.orders).insert(OrdersCompanion.insert(
            id: newId(),
            platformId: 'platform-palsu',
            orderedAt: DateTime.now(),
            grossFare: 10000,
            paymentMethod: PaymentMethod.cash,
          )),
      throwsA(anything),
    );
  });

  test('Komisi negatif ditolak', () async {
    await expectLater(
      db.into(db.orders).insert(OrdersCompanion.insert(
            id: newId(),
            platformId: PlatformIds.grab,
            orderedAt: DateTime.now(),
            grossFare: 10000,
            paymentMethod: PaymentMethod.qris,
            commission: const Value(-1),
          )),
      throwsA(anything),
    );
  });

  test('Saldo awal menjadi riwayat, tidak menimpa', () async {
    Future<void> catat(int jumlah, DateTime waktu) {
      return db.into(db.balanceSnapshots).insert(
            BalanceSnapshotsCompanion.insert(
              id: newId(),
              walletType: WalletType.maximCredit,
              platformId: const Value(PlatformIds.maxim),
              amount: jumlah,
              kind: SnapshotKind.starting,
              recordedAt: waktu,
            ),
          );
    }

    await catat(50000, DateTime(2026, 12, 8, 7));
    await catat(72000, DateTime(2026, 12, 9, 7));

    final rows = await (db.select(db.balanceSnapshots)
          ..orderBy([(s) => OrderingTerm.asc(s.recordedAt)]))
        .get();
    expect(rows.length, 2);
    expect(rows.first.amount, 50000); // catatan kemarin tetap utuh
    expect(rows.last.amount, 72000);
  });

  test('newId selalu unik', () {
    final ids = {for (var i = 0; i < 1000; i++) newId()};
    expect(ids.length, 1000);
  });
}