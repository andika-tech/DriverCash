import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/wallet_info.dart';
import '../../../../data/models/enums.dart';
import '../../../wallet/application/wallet_providers.dart';

/// Saldo dompet saat ini di Beranda (terpisah dari laba bersih).
class BalancesCard extends ConsumerWidget {
  const BalancesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final saldo = ref.watch(balancesProvider).value ?? const {};

    Widget baris(WalletType t) {
      final n = saldo[t] ?? 0;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(namaDompet(t), style: tema.textTheme.bodyMedium),
            Text(
              formatRupiah(n),
              style: tema.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: n < 0 ? AppColors.red : null,
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Saldo Saat Ini',
                style: tema.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const Divider(height: 20),
            baris(WalletType.maximCredit),
            baris(WalletType.grabDriver),
            baris(WalletType.cashOnHand),
            const SizedBox(height: 6),
            Text('Saldo bukan laba. Cocokkan di tab Dompet.',
                style: tema.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}