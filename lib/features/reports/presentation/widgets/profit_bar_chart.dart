import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../data/models/report_data.dart';

/// Grafik batang laba bersih per hari. Angka uang tetap int;
/// konversi ke double hanya untuk menggambar.
class ProfitBarChart extends StatelessWidget {
  const ProfitBarChart({super.key, required this.days});

  final List<DayTotal> days;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final lebar = days.length <= 7 ? 18.0 : (days.length <= 31 ? 6.0 : 2.0);

    var terendah = 0;
    var tertinggi = 0;
    for (final d in days) {
      terendah = math.min(terendah, d.profit);
      tertinggi = math.max(tertinggi, d.profit);
    }
    if (tertinggi == terendah) tertinggi = terendah + 1;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Laba Bersih per Hari',
                style: tema.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            SizedBox(
              height: 180,
              child: BarChart(
                BarChartData(
                  minY: terendah.toDouble(),
                  maxY: tertinggi.toDouble(),
                  barGroups: [
                    for (var i = 0; i < days.length; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: days[i].profit.toDouble(),
                            color: days[i].profit >= 0
                                ? AppColors.green
                                : AppColors.red,
                            width: lebar,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ],
                      ),
                  ],
                  titlesData: const FlTitlesData(show: false),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barTouchData: BarTouchData(enabled: false),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(formatTanggalPendek(days.first.day),
                    style: tema.textTheme.bodySmall),
                Text(formatTanggalPendek(days.last.day),
                    style: tema.textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}