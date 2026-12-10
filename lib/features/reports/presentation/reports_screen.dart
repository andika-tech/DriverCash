import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/report_range.dart';
import '../../../data/models/report_data.dart';
import '../../dashboard/presentation/widgets/metric_tile.dart';
import '../../dashboard/presentation/widgets/platform_summary_card.dart';
import '../application/report_providers.dart';
import 'widgets/platform_comparison_card.dart';
import 'widgets/profit_bar_chart.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  ReportPeriod _period = ReportPeriod.harian;
  DateTime _anchor = DateTime.now();
  DateRange? _custom;

  Future<void> _pilihPeriode(ReportPeriod p) async {
    if (p == ReportPeriod.kustom) {
      await _pilihRentang();
      return;
    }
    setState(() {
      _period = p;
      _anchor = DateTime.now();
    });
  }

  Future<void> _pilihRentang() async {
    final hasil = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _custom == null
          ? null
          : DateTimeRange(
              start: _custom!.from,
              end: DateTime(_custom!.toExclusive.year,
                  _custom!.toExclusive.month, _custom!.toExclusive.day - 1),
            ),
    );
    if (hasil == null || !mounted) return;
    setState(() {
      _period = ReportPeriod.kustom;
      _custom = DateRange(awalHari(hasil.start), awalHariBerikutnya(hasil.end));
    });
  }

  void _geser(int arah) {
    setState(() => _anchor = geserAnchor(_period, _anchor, arah));
  }

  bool get _bisaMaju {
    final depan = rangeFor(_period, geserAnchor(_period, _anchor, 1));
    return !depan.from.isAfter(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    final range = rangeFor(_period, _anchor, custom: _custom);
    final data = ref.watch(reportProvider(range));
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Laporan')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(reportProvider);
          await ref.read(reportProvider(range).future);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in ReportPeriod.values)
                  ChoiceChip(
                    label: Text(p.label),
                    selected: _period == p,
                    onSelected: (_) => _pilihPeriode(p),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (_period != ReportPeriod.kustom)
                  IconButton(
                    tooltip: 'Sebelumnya',
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () => _geser(-1),
                  ),
                Expanded(
                  child: Text(
                    labelRange(_period, range),
                    textAlign: TextAlign.center,
                    style: tema.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                if (_period != ReportPeriod.kustom)
                  IconButton(
                    tooltip: 'Berikutnya',
                    icon: const Icon(Icons.chevron_right),
                    onPressed: _bisaMaju ? () => _geser(1) : null,
                  )
                else
                  IconButton(
                    tooltip: 'Ubah tanggal',
                    icon: const Icon(Icons.edit_calendar_outlined),
                    onPressed: _pilihRentang,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            ...data.when(
              loading: () => const [
                Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
              error: (e, _) => [Text('Gagal memuat laporan: $e')],
              data: (d) => _isi(context, d, range),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _isi(BuildContext context, ReportData d, DateRange range) {
    final tema = Theme.of(context);
    final s = d.summary;
    final banyakHari = range.dayCount > 1;
    final positif = s.netProfit >= 0;
    final adaData = s.orderCount > 0 || s.totalExpenses > 0;

    return [
      Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Laba Bersih', style: tema.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(
                formatRupiah(s.netProfit),
                style: tema.textTheme.headlineLarge?.copyWith(
                  color: positif ? AppColors.green : AppColors.red,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                banyakHari && d.activeDays > 0
                    ? 'Rata-rata ${formatRupiah(d.averageProfitPerActiveDay)} '
                        'per hari kerja (${d.activeDays} hari)'
                    : 'Setelah komisi, pajak, dan pengeluaran',
                style: tema.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
      if (!adaData) ...[
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.info_outline),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('Belum ada data pada periode ini.',
                      style: tema.textTheme.bodyMedium),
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
              label: 'Pendapatan kotor', value: formatRupiah(s.grossFare)),
          MetricTile(
              label: 'Total komisi',
              value: formatRupiah(-s.commission),
              valueColor: s.commission > 0 ? AppColors.red : null),
          MetricTile(
              label: 'Total pajak',
              value: formatRupiah(-s.tax),
              valueColor: s.tax > 0 ? AppColors.red : null),
          MetricTile(
              label: 'Bonus + Tip', value: formatRupiah(s.bonus + s.tip)),
          MetricTile(
              label: 'Total pengeluaran',
              value: formatRupiah(-s.totalExpenses),
              valueColor: s.totalExpenses > 0 ? AppColors.red : null),
          MetricTile(label: 'Orderan selesai', value: '${s.orderCount}'),
        ],
      ),
      if (banyakHari && d.days.any((x) => x.adaAktivitas)) ...[
        const SizedBox(height: 12),
        ProfitBarChart(days: d.days),
      ],
      const SizedBox(height: 12),
      PlatformComparisonCard(summary: s),
      const SizedBox(height: 20),
      Text('Rincian Per Platform',
          style: tema.textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      for (final p in s.platforms) ...[
        PlatformSummaryCard(summary: p),
        const SizedBox(height: 12),
      ],
      if (s.unassignedExpenses > 0)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            'Termasuk pengeluaran tanpa platform: '
            '${formatRupiah(s.unassignedExpenses)}',
            style: tema.textTheme.bodySmall,
          ),
        ),
      if (banyakHari && d.days.any((x) => x.adaAktivitas)) ...[
        const SizedBox(height: 8),
        Text('Rincian Per Hari',
            style: tema.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        for (final h in d.days.reversed.where((x) => x.adaAktivitas))
          Card(
            child: ListTile(
              dense: true,
              title: Text(formatTanggal(h.day)),
              subtitle: Text(
                '${h.orders} orderan • pengeluaran ${formatRupiah(-h.expenses)}',
              ),
              trailing: Text(
                formatRupiah(h.profit),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: h.profit >= 0 ? AppColors.green : AppColors.red,
                ),
              ),
            ),
          ),
      ],
      const SizedBox(height: 12),
      Text(
        'Laba bersih = pendapatan kotor - komisi - pajak + bonus + tip - pengeluaran. '
        'Uang makanan pelanggan tidak termasuk.',
        style: tema.textTheme.bodySmall,
      ),
      const SizedBox(height: 24),
    ];
  }
}