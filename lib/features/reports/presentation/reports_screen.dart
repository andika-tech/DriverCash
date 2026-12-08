import 'package:flutter/material.dart';

import '../../../core/widgets/placeholder_screen.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      judul: 'Laporan',
      ikon: Icons.bar_chart_rounded,
      keterangan: 'Laporan harian, mingguan, dan bulanan akan tampil di sini (Phase 7).',
    );
  }
}