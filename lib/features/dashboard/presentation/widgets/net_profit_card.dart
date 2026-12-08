import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';

/// Kartu besar: laba bersih hari ini.
class NetProfitCard extends StatelessWidget {
  const NetProfitCard({super.key, required this.netProfit});

  final int netProfit;

  @override
  Widget build(BuildContext context) {
    final positif = netProfit >= 0;
    final warna = positif ? AppColors.green : AppColors.red;
    final tema = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Laba Bersih Hari Ini', style: tema.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              formatRupiah(netProfit),
              style: tema.textTheme.headlineLarge?.copyWith(
                color: warna,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Setelah komisi, pajak, dan pengeluaran',
              style: tema.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}