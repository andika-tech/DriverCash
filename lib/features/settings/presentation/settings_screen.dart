import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/platform_info.dart';
import '../../../data/models/enums.dart';
import '../../wallet/application/wallet_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Aturan Dompet',
              style: tema.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (final id in [PlatformIds.maxim, PlatformIds.grab])
                  _Saklar(platformId: id, nama: platformName(id)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Aktif: komisi dan pajak orderan tunai dipotong dari saldo platform '
            '(tunai di tangan tetap utuh). Nonaktif: dipotong dari tunai di tangan. '
            'Perubahan hanya berlaku untuk orderan yang dicatat setelahnya. '
            'Cocokkan dengan saldo asli di tab Dompet untuk memastikan aturannya benar.',
            style: tema.textTheme.bodySmall,
          ),
          const SizedBox(height: 20),
          const Card(
            child: ListTile(
              leading: Icon(Icons.backup_outlined),
              title: Text('Backup dan restore data'),
              subtitle: Text('Segera hadir di Phase 8.'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Saklar extends ConsumerWidget {
  const _Saklar({required this.platformId, required this.nama});

  final String platformId;
  final String nama;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nilai =
        ref.watch(cashCommissionFromPlatformProvider(platformId)).value ?? true;
    return SwitchListTile(
      title: Text('$nama: komisi tunai dari saldo platform'),
      value: nilai,
      onChanged: (v) => ref
          .read(walletControllerProvider)
          .setCashCommissionFromPlatform(platformId, v),
    );
  }
}