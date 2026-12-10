import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/database.dart';
import '../../../data/models/order_input.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../shared/providers/database_provider.dart';
import '../../dashboard/application/dashboard_providers.dart';
import '../../reports/application/report_providers.dart';
import '../../wallet/application/wallet_providers.dart';

final orderRepositoryProvider = Provider<OrderRepository>(
  (ref) => OrderRepository(ref.watch(databaseProvider)),
);

/// Daftar orderan yang selalu mengikuti isi database.
final ordersStreamProvider = StreamProvider<List<Order>>(
  (ref) => ref.watch(orderRepositoryProvider).watchAll(),
);

/// Penyimpanan/penghapusan orderan + memperbarui Beranda sesudahnya.
class OrderController {
  OrderController(this._ref);

  final Ref _ref;

  OrderRepository get _repo => _ref.read(orderRepositoryProvider);

  Future<void> save(OrderInput input, {String? existingId}) async {
    if (existingId == null) {
      await _repo.add(input);
    } else {
      await _repo.update(existingId, input);
    }
    _ref.invalidate(todaySummaryProvider);
    invalidateWalletData(_ref);
    _ref.invalidate(reportProvider);
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    _ref.invalidate(todaySummaryProvider);
    invalidateWalletData(_ref);
    _ref.invalidate(reportProvider);
  }
}

final orderControllerProvider =
    Provider<OrderController>((ref) => OrderController(ref));