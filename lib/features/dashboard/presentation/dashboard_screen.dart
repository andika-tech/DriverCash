import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/daily_summary.dart';
import '../application/dashboard_providers.dart';
import 'widgets/balances_card.dart';
import 'widgets/metric_tile.dart';
import 'widgets/net_profit_card.dart';
import 'widgets/platform_summary_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ringkasan = ref.watch(todaySummaryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Beranda')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(todaySummaryProvider);
          await ref.read(todaySummaryProvider.future);
        },
        child: ringkasan.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(
            children: [
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Gagal memuat data: $e'),
              ),
            ],
          ),
          data: (s) => _Isi(summary: s),
        ),
      ),
    );
  }
}

class _Isi extends StatelessWidget {
  const _Isi({required this.summary});

  final DailySummary summary;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        NetProfitCard(netProfit: summary.netProfit),
        if (summary.orderCount == 0) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.info_outline),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Belum ada orderan hari ini. Catat orderan di tab Orderan.',
                      style: tema.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 2.1,
          children: [
            MetricTile(
                label: 'Pendapatan kotor', value: formatRupiah(summary.grossFare)),
            MetricTile(
                label: 'Total komisi',
                value: formatRupiah(-summary.commission),
                valueColor: summary.commission > 0 ? AppColors.red : null),
            MetricTile(
                label: 'Total pajak',
                value: formatRupiah(-summary.tax),
                valueColor: summary.tax > 0 ? AppColors.red : null),
            MetricTile(
                label: 'Bonus + Tip',
                value: formatRupiah(summary.bonus + summary.tip)),
            MetricTile(
                label: 'Total pengeluaran',
                value: formatRupiah(-summary.totalExpenses),
                valueColor: summary.totalExpenses > 0 ? AppColors.red : null),
            MetricTile(label: 'Orderan selesai', value: '${summary.orderCount}'),
          ],
        ),
        const SizedBox(height: 20),
        const BalancesCard(),
        const SizedBox(height: 20),
        Text('Per Platform',
            style:
                tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        for (final p in summary.platforms) ...[
          PlatformSummaryCard(summary: p),
          const SizedBox(height: 12),
        ],
        if (summary.unassignedExpenses > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Termasuk pengeluaran tanpa platform: '
              '${formatRupiah(summary.unassignedExpenses)}',
              style: tema.textTheme.bodySmall,
            ),
          ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.account_balance_wallet_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Cocokkan saldo dengan aplikasi Maxim/Grab di tab Dompet.',
                    style: tema.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}