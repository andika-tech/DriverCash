import 'package:flutter/material.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/platform_info.dart';
import '../../../../data/models/daily_summary.dart';

/// Perbandingan kontribusi pendapatan bersih orderan: Maxim vs Grab.
class PlatformComparisonCard extends StatelessWidget {
  const PlatformComparisonCard({super.key, required this.summary});

  final DailySummary summary;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final total = summary.platforms.fold<int>(0, (a, p) => a + p.netOrderIncome);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Perbandingan Platform',
                style: tema.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text('Berdasarkan pendapatan bersih orderan',
                style: tema.textTheme.bodySmall),
            const SizedBox(height: 12),
            for (final p in summary.platforms) ...[
              Builder(builder: (context) {
                final persen = (total > 0 && p.netOrderIncome > 0)
                    ? (p.netOrderIncome * 100) ~/ total
                    : 0;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(p.platformName,
                            style: tema.textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600)),
                        const Spacer(),
                        Text(
                          '${p.orderCount} orderan • '
                          '${formatRupiah(p.netOrderIncome)} • $persen%',
                          style: tema.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: persen / 100,
                      minHeight: 8,
                      color: platformColor(p.platformId),
                      backgroundColor: Colors.black12,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 12),
                  ],
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}