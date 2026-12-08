import 'package:drift/drift.dart';

import '../../core/utils/id_generator.dart';
import '../database/database.dart';
import '../models/order_input.dart';
import 'wallet_repository.dart';

class OrderRepository {
  OrderRepository(this._db) : _wallet = WalletRepository(_db);

  final AppDatabase _db;
  final WalletRepository _wallet;

  /// Semua orderan, yang terbaru di atas. Otomatis memperbarui saat data berubah.
  Stream<List<Order>> watchAll() {
    return (_db.select(_db.orders)
          ..orderBy([(o) => OrderingTerm.desc(o.orderedAt)]))
        .watch();
  }

  Future<Order?> getById(String id) {
    return (_db.select(_db.orders)..where((o) => o.id.equals(id)))
        .getSingleOrNull();
  }

  /// Menyimpan orderan + mutasi dompetnya dalam satu transaksi.
  Future<String> add(OrderInput input) {
    return _db.transaction(() async {
      final id = newId();
      await _db.into(_db.orders).insert(OrdersCompanion.insert(
            id: id,
            platformId: input.platformId,
            orderedAt: input.orderedAt,
            grossFare: input.grossFare,
            paymentMethod: input.paymentMethod,
            commission: Value(input.commission),
            tax: Value(input.tax),
            bonus: Value(input.bonus),
            tip: Value(input.tip),
            notes: Value(input.notes),
          ));
      await _wallet.postOrder(orderId: id, input: input);
      return id;
    });
  }

  /// Mengubah orderan; mutasi dompet lama dihapus lalu dibuat ulang.
  Future<void> update(String id, OrderInput input) {
    return _db.transaction(() async {
      await (_db.update(_db.orders)..where((o) => o.id.equals(id))).write(
        OrdersCompanion(
          platformId: Value(input.platformId),
          orderedAt: Value(input.orderedAt),
          grossFare: Value(input.grossFare),
          paymentMethod: Value(input.paymentMethod),
          commission: Value(input.commission),
          tax: Value(input.tax),
          bonus: Value(input.bonus),
          tip: Value(input.tip),
          notes: Value(input.notes),
        ),
      );
      await _wallet.removeForOrder(id);
      await _wallet.postOrder(orderId: id, input: input);
    });
  }

  /// Menghapus orderan beserta mutasi dompetnya, dalam satu transaksi.
  Future<void> delete(String id) {
    return _db.transaction(() async {
      await _wallet.removeForOrder(id);
      await (_db.delete(_db.orders)..where((o) => o.id.equals(id))).go();
    });
  }
}