import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../data/models/daily_summary.dart';

/// Ringkasan satu platform (Maxim atau Grab). Tidak dicampur.
class PlatformSummaryCard extends StatelessWidget {
  const PlatformSummaryCard({super.key, required this.summary});

  final PlatformSummary summary;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = summary.netProfit >= 0 ? AppColors.green : AppColors.red;

    Widget baris(String label, String nilai, {Color? warnaNilai}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: tema.textTheme.bodyMedium),
              Text(nilai,
                  style: tema.textTheme.bodyMedium
                      ?.copyWith(color: warnaNilai, fontWeight: FontWeight.w600)),
            ],
          ),
        );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(summary.platformName,
                    style: tema.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const Spacer(),
                Text('${summary.orderCount} orderan',
                    style: tema.textTheme.bodySmall),
              ],
            ),
            const Divider(height: 20),
            baris('Pendapatan kotor', formatRupiah(summary.grossFare)),
            baris('Komisi', formatRupiah(-summary.commission),
                warnaNilai: summary.commission > 0 ? AppColors.red : null),
            baris('Pajak', formatRupiah(-summary.tax),
                warnaNilai: summary.tax > 0 ? AppColors.red : null),
            baris('Bonus + Tip', formatRupiah(summary.bonus + summary.tip)),
            baris('Pengeluaran', formatRupiah(-summary.expenses),
                warnaNilai: summary.expenses > 0 ? AppColors.red : null),
            const Divider(height: 20),
            baris('Laba bersih', formatRupiah(summary.netProfit),
                warnaNilai: warna),
          ],
        ),
      ),
    );
  }
}