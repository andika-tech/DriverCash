import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/expense_info.dart';
import '../../../core/utils/platform_info.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../data/database/database.dart';
import '../../../data/models/enums.dart';
import '../application/expense_providers.dart';

class ExpensesList extends ConsumerStatefulWidget {
  const ExpensesList({super.key});

  @override
  ConsumerState<ExpensesList> createState() => _ExpensesListState();
}

class _ExpensesListState extends ConsumerState<ExpensesList> {
  /// null = semua kategori.
  ExpenseCategory? _filter;

  /// Pengeluaran yang baru digeser hapus: disembunyikan seketika.
  final _dihapus = <String>{};

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(expensesStreamProvider);

    return Column(
      children: [
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            children: [
              _chip('Semua', null),
              for (final k in ExpenseCategory.values) ...[
                const SizedBox(width: 8),
                _chip(k.label, k),
              ],
            ],
          ),
        ),
        Expanded(
          child: data.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Gagal memuat pengeluaran: $e')),
            data: _daftar,
          ),
        ),
      ],
    );
  }

  Widget _chip(String label, ExpenseCategory? k) {
    return ChoiceChip(
      label: Text(label),
      selected: _filter == k,
      onSelected: (_) => setState(() => _filter = k),
    );
  }

  Widget _daftar(List<Expense> semua) {
    final items = semua
        .where((e) => !_dihapus.contains(e.id))
        .where((e) => _filter == null || e.category == _filter)
        .toList();

    if (items.isEmpty) return _Kosong(adaFilter: _filter != null);

    final grup = <DateTime, List<Expense>>{};
    for (final e in items) {
      grup.putIfAbsent(awalHari(e.spentAt), () => []).add(e);
    }

    final anak = <Widget>[];
    grup.forEach((hari, daftar) {
      final total = daftar.fold<int>(0, (a, e) => a + e.amount);
      anak.add(_HeaderHari(
        label: labelHari(hari),
        jumlah: daftar.length,
        total: total,
      ));
      for (final e in daftar) {
        anak.add(_baris(e));
      }
    });

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: anak,
    );
  }

  Widget _baris(Expense e) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Dismissible(
        key: ValueKey(e.id),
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
          judul: 'Hapus pengeluaran?',
          isi: 'Pengeluaran ini akan dihapus permanen dari riwayat dan perhitungan.',
        ),
        onDismissed: (_) => _hapus(e),
        child: _ExpenseTile(
          expense: e,
          onTap: () => context.push(AppRoutes.pengeluaranUbah(e.id)),
        ),
      ),
    );
  }

  Future<void> _hapus(Expense e) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _dihapus.add(e.id));
    try {
      await ref.read(expenseControllerProvider).delete(e.id);
      messenger.showSnackBar(
        const SnackBar(content: Text('Pengeluaran dihapus.')),
      );
    } catch (err) {
      if (mounted) setState(() => _dihapus.remove(e.id));
      messenger.showSnackBar(SnackBar(content: Text('Gagal menghapus: $err')));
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
            '$jumlah pengeluaran • ${formatRupiah(-total)}',
            style: tema.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({required this.expense, required this.onTap});

  final Expense expense;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final platform = expense.platformId == null
        ? 'Tanpa platform'
        : platformName(expense.platformId!);
    final ket = (expense.description ?? '').trim();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AppColors.red.withValues(alpha: 0.12),
          child: Icon(ikonKategori(expense.category), color: AppColors.red),
        ),
        title: Text(
          formatRupiah(-expense.amount),
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.red,
          ),
        ),
        subtitle: Text(
          '${expense.category.label} • ${formatJam(expense.spentAt)} • $platform'
          '${ket.isEmpty ? '' : '\n$ket'}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: ket.isNotEmpty,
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
            Icon(Icons.receipt_long_rounded,
                size: 64, color: tema.colorScheme.secondary),
            const SizedBox(height: 12),
            Text(
              adaFilter
                  ? 'Tidak ada pengeluaran di kategori ini'
                  : 'Belum ada pengeluaran',
              style: tema.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Ketuk "Catat Pengeluaran" untuk mulai mencatat.',
              style: tema.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}