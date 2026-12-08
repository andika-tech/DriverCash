import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/finance_calculator.dart';
import '../../../core/utils/platform_info.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../data/database/database.dart';
import '../../../data/models/enums.dart';
import '../../expenses/presentation/expenses_list.dart';
import '../application/order_providers.dart';

int _bersih(Order o) => FinanceCalculator.netOrderIncome(
      grossFare: o.grossFare,
      commission: o.commission,
      tax: o.tax,
      bonus: o.bonus,
      tip: o.tip,
    );

class OrdersList extends ConsumerStatefulWidget {
  const OrdersList({super.key});

  @override
  ConsumerState<OrdersList> createState() => _OrdersListState();
}

class _OrdersListState extends ConsumerState<OrdersList> {
  /// null = semua platform.
  String? _filter;

  /// Orderan yang baru digeser hapus: disembunyikan seketika agar
  /// widget Dismissible langsung lepas dari layar.
  final _dihapus = <String>{};

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(ordersStreamProvider);

    return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                _chip('Semua', null),
                const SizedBox(width: 8),
                _chip('Maxim', PlatformIds.maxim),
                const SizedBox(width: 8),
                _chip('Grab', PlatformIds.grab),
              ],
            ),
          ),
          Expanded(
            child: orders.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Gagal memuat orderan: $e')),
              data: _daftar,
            ),
          ),
        ],
    );
  }

  Widget _chip(String label, String? id) {
    return ChoiceChip(
      label: Text(label),
      selected: _filter == id,
      onSelected: (_) => setState(() => _filter = id),
    );
  }

  Widget _daftar(List<Order> semua) {
    final orders = semua
        .where((o) => !_dihapus.contains(o.id))
        .where((o) => _filter == null || o.platformId == _filter)
        .toList();

    if (orders.isEmpty) return _Kosong(adaFilter: _filter != null);

    // Kelompokkan per hari (urutan sudah terbaru -> terlama).
    final grup = <DateTime, List<Order>>{};
    for (final o in orders) {
      grup.putIfAbsent(awalHari(o.orderedAt), () => []).add(o);
    }

    final anak = <Widget>[];
    grup.forEach((hari, daftar) {
      final total = daftar.fold<int>(0, (a, o) => a + _bersih(o));
      anak.add(_HeaderHari(
        label: labelHari(hari),
        jumlah: daftar.length,
        total: total,
      ));
      for (final o in daftar) {
        anak.add(_baris(o));
      }
    });

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: anak,
    );
  }

  Widget _baris(Order o) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Dismissible(
        key: ValueKey(o.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: AppColors.red,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.delete_outline, color: Colors.white),
        ),
        confirmDismiss: (_) => konfirmasiHapus(
          context,
          judul: 'Hapus orderan?',
          isi: 'Orderan ini akan dihapus permanen dari riwayat dan perhitungan.',
        ),
        onDismissed: (_) => _hapus(o),
        child: _OrderTile(
          order: o,
          onTap: () => context.push(AppRoutes.orderUbah(o.id)),
        ),
      ),
    );
  }

  Future<void> _hapus(Order o) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _dihapus.add(o.id));
    try {
      await ref.read(orderControllerProvider).delete(o.id);
      messenger.showSnackBar(
        const SnackBar(content: Text('Orderan dihapus.')),
      );
    } catch (e) {
      if (mounted) setState(() => _dihapus.remove(o.id));
      messenger.showSnackBar(SnackBar(content: Text('Gagal menghapus: $e')));
    }
  }
}

class _HeaderHari extends StatelessWidget {
  const _HeaderHari({
    required this.label,
    required this.jumlah,
    required this.total,
  });

  final String label;
  final int jumlah;
  final int total;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
      child: Row(
        children: [
          Text(
            label,
            style: tema.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const Spacer(),
          Text(
            '$jumlah orderan â€¢ ${formatRupiah(total)}',
            style: tema.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order, required this.onTap});

  final Order order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final net = _bersih(order);
    final potongan = order.commission + order.tax;
    final nama = platformName(order.platformId);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: platformColor(order.platformId),
          child: Text(
            nama.isEmpty ? '?' : nama[0],
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        title: Text(
          formatRupiah(net),
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: net >= 0 ? AppColors.green : AppColors.red,
          ),
        ),
        subtitle: Text(
          '$nama â€¢ ${formatJam(order.orderedAt)} â€¢ ${order.paymentMethod.label}\n'
          'Kotor ${formatRupiah(order.grossFare)} â€¢ '
          'Potongan ${formatRupiah(potongan)}',
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _Kosong extends StatelessWidget {
  const _Kosong({required this.adaFilter});

  final bool adaFilter;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.two_wheeler_rounded,
                size: 64, color: tema.colorScheme.secondary),
            const SizedBox(height: 12),
            Text(
              adaFilter ? 'Tidak ada orderan di platform ini' : 'Belum ada orderan',
              style: tema.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Ketuk "Catat Orderan" untuk mulai mencatat.',
              style: tema.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Tab "Orderan": dua sub-tab (Orderan | Pengeluaran) + tombol tambah yang menyesuaikan.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _tab.addListener(() {
      // Ganti tombol tambah setelah perpindahan sub-tab selesai.
      if (!_tab.indexIsChanging) setState(() {});
    });
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final diOrderan = _tab.index == 0;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orderan'),
        bottom: TabBar(
          controller: _tab,
          indicatorColor: AppColors.green,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Orderan'),
            Tab(text: 'Pengeluaran'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(
          diOrderan ? AppRoutes.orderBaru : AppRoutes.pengeluaranBaru,
        ),
        icon: const Icon(Icons.add),
        label: Text(diOrderan ? 'Catat Orderan' : 'Catat Pengeluaran'),
      ),
      body: TabBarView(
        controller: _tab,
        children: const [
          OrdersList(),
          ExpensesList(),
        ],
      ),
    );
  }
}