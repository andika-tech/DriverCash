import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/platform_info.dart';
import '../../../data/backup/backup_service.dart';
import '../../../data/models/enums.dart';
import '../../wallet/application/wallet_providers.dart';
import '../application/backup_providers.dart';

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
          Text('Backup dan Restore',
              style: tema.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const _BackupKartu(),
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

class _BackupKartu extends ConsumerStatefulWidget {
  const _BackupKartu();

  @override
  ConsumerState<_BackupKartu> createState() => _BackupKartuState();
}

class _BackupKartuState extends ConsumerState<_BackupKartu> {
  bool _sibuk = false;

  Future<void> _backup() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sibuk = true);
    try {
      final s = await ref.read(backupControllerProvider).backupDanBagikan();
      messenger.showSnackBar(SnackBar(
        content: Text(
            'Backup dibuat: ${s.orders} orderan, ${s.expenses} pengeluaran.'),
      ));
    } on BackupException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal membuat backup: $e')));
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  Future<void> _pulihkan() async {
    final messenger = ScaffoldMessenger.of(context);
    final ctrl = ref.read(backupControllerProvider);
    setState(() => _sibuk = true);
    try {
      final json = await ctrl.pilihFile();
      if (json == null) return; // dibatalkan
      final info = ctrl.inspect(json);
      if (!mounted) return;

      final ya = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Pulihkan data?'),
          content: Text(
            'Semua data sekarang akan DIGANTI dengan isi backup:\n\n'
            '• ${info.orders} orderan\n'
            '• ${info.expenses} pengeluaran\n'
            '• ${info.walletTransactions} mutasi dompet\n'
            '${info.exportedAt == null ? '' : '\nDibuat: ${formatTanggalPendek(info.exportedAt!)} ${formatJam(info.exportedAt!)}\n'}'
            '\nSaran: lakukan "Backup & Bagikan" dulu jika data sekarang masih penting.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.red),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Pulihkan'),
            ),
          ],
        ),
      );
      if (ya != true) return;

      final s = await ctrl.pulihkan(json);
      messenger.showSnackBar(SnackBar(
        content: Text(
            'Data dipulihkan: ${s.orders} orderan, ${s.expenses} pengeluaran.'),
      ));
    } on BackupException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text('Gagal memulihkan: $e. Data lama tidak berubah.'),
      ));
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Data tersimpan hanya di HP ini. Buat backup berkala dan simpan '
              'di Google Drive atau kirim ke diri sendiri, agar data aman '
              'jika HP hilang atau diganti.',
              style: tema.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _sibuk ? null : _backup,
              icon: const Icon(Icons.ios_share_rounded),
              label: const Text('Backup & Bagikan'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _sibuk ? null : _pulihkan,
              icon: const Icon(Icons.restore_rounded),
              label: const Text('Pulihkan dari File'),
            ),
            if (_sibuk) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
            ],
          ],
        ),
      ),
    );
  }
}