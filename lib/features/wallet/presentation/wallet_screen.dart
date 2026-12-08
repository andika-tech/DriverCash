import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/rupiah_input.dart';
import '../../../core/utils/wallet_info.dart';
import '../../../data/database/database.dart';
import '../../../data/models/enums.dart';
import '../application/wallet_providers.dart';

class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saldo = ref.watch(balancesProvider);
    final riwayat =
        ref.watch(walletHistoryProvider).value ?? const <WalletTransaction>[];
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Dompet')),
      body: saldo.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Gagal memuat saldo: $e')),
        data: (m) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(balancesProvider);
            ref.invalidate(walletHistoryProvider);
            await ref.read(balancesProvider.future);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              _WalletCard(
                judul: namaDompet(WalletType.maximCredit),
                saldo: m[WalletType.maximCredit] ?? 0,
                aksi: _aksiPlatform(
                    context, ref, WalletType.maximCredit, PlatformIds.maxim,
                    m[WalletType.maximCredit] ?? 0),
              ),
              const SizedBox(height: 12),
              _WalletCard(
                judul: namaDompet(WalletType.grabDriver),
                saldo: m[WalletType.grabDriver] ?? 0,
                aksi: _aksiPlatform(
                    context, ref, WalletType.grabDriver, PlatformIds.grab,
                    m[WalletType.grabDriver] ?? 0),
              ),
              const SizedBox(height: 12),
              _WalletCard(
                judul: namaDompet(WalletType.cashOnHand),
                saldo: m[WalletType.cashOnHand] ?? 0,
                catatan: (m[WalletType.cashOnHand] ?? 0) < 0
                    ? 'Saldo negatif: isi "Saldo Awal" tunai agar akurat.'
                    : null,
                aksi: [
                  _tombol('Saldo Awal', () => _aturSaldo(context, ref,
                      WalletType.cashOnHand, null, SnapshotKind.starting,
                      m[WalletType.cashOnHand] ?? 0)),
                  _tombol('Cocokkan', () => _aturSaldo(context, ref,
                      WalletType.cashOnHand, null, SnapshotKind.reconciliation,
                      m[WalletType.cashOnHand] ?? 0)),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Saldo dompet bukan laba. Laba bersih ada di Beranda. '
                          'Gunakan "Cocokkan" untuk menyamakan dengan saldo '
                          'asli di aplikasi Maxim/Grab.',
                          style: tema.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text('Riwayat Mutasi',
                  style: tema.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              if (riwayat.isEmpty)
                Text('Belum ada mutasi.', style: tema.textTheme.bodySmall),
              for (final t in riwayat) _MutasiTile(t: t),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tombol(String label, VoidCallback onPressed) =>
      OutlinedButton(onPressed: onPressed, child: Text(label));

  List<Widget> _aksiPlatform(BuildContext context, WidgetRef ref,
      WalletType dompet, String platformId, int saldo) {
    return [
      _tombol('Saldo Awal', () => _aturSaldo(
          context, ref, dompet, platformId, SnapshotKind.starting, saldo)),
      _tombol('Cocokkan', () => _aturSaldo(context, ref, dompet, platformId,
          SnapshotKind.reconciliation, saldo)),
      _tombol('Isi Saldo', () => _mutasi(context, ref, dompet, platformId,
          masuk: true)),
      _tombol('Tarik', () => _mutasi(context, ref, dompet, platformId,
          masuk: false)),
    ];
  }
}

String _tanda(int n) => n > 0 ? '+${formatRupiah(n)}' : formatRupiah(n);

Future<void> _aturSaldo(
  BuildContext context,
  WidgetRef ref,
  WalletType dompet,
  String? platformId,
  SnapshotKind kind,
  int hitungan,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final awal = kind == SnapshotKind.starting;
  final jumlah = await showDialog<int>(
    context: context,
    builder: (_) => _JumlahDialog(
      judul: awal ? 'Saldo awal' : 'Cocokkan saldo',
      bantuan: awal
          ? 'Masukkan saldo ${namaDompet(dompet)} sebelum mulai bekerja.\n'
              'Menurut aplikasi sekarang: ${formatRupiah(hitungan)}'
          : 'Masukkan saldo asli yang tampil di aplikasi platform.\n'
              'Menurut hitungan DriverCash: ${formatRupiah(hitungan)}',
      aksi: 'Simpan',
    ),
  );
  if (jumlah == null) return;
  final selisih = await ref.read(walletControllerProvider).setBalance(
        walletType: dompet,
        platformId: platformId,
        actual: jumlah,
        kind: kind,
      );
  messenger.showSnackBar(SnackBar(
    content: Text(selisih == 0
        ? 'Saldo sudah cocok.'
        : 'Selisih ${_tanda(selisih)} dicatat sebagai penyesuaian.'),
  ));
}

Future<void> _mutasi(
  BuildContext context,
  WidgetRef ref,
  WalletType dompet,
  String platformId, {
  required bool masuk,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final jumlah = await showDialog<int>(
    context: context,
    builder: (_) => _JumlahDialog(
      judul: masuk ? 'Isi saldo' : 'Tarik saldo',
      bantuan: masuk
          ? 'Jumlah yang ditambahkan ke ${namaDompet(dompet)}.'
          : 'Jumlah yang ditarik dari ${namaDompet(dompet)}.',
      aksi: 'Catat',
    ),
  );
  if (jumlah == null) return;
  if (jumlah <= 0) {
    messenger.showSnackBar(
        const SnackBar(content: Text('Jumlah harus lebih dari Rp 0.')));
    return;
  }
  await ref.read(walletControllerProvider).addManual(
        walletType: dompet,
        platformId: platformId,
        type: masuk ? WalletTxType.topUp : WalletTxType.withdrawal,
        jumlah: jumlah,
      );
  messenger.showSnackBar(const SnackBar(content: Text('Mutasi dicatat.')));
}

class _WalletCard extends StatelessWidget {
  const _WalletCard({
    required this.judul,
    required this.saldo,
    required this.aksi,
    this.catatan,
  });

  final String judul;
  final int saldo;
  final List<Widget> aksi;
  final String? catatan;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(judul, style: tema.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              formatRupiah(saldo),
              style: tema.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: saldo < 0 ? AppColors.red : null,
              ),
            ),
            if (catatan != null) ...[
              const SizedBox(height: 4),
              Text(catatan!,
                  style: tema.textTheme.bodySmall
                      ?.copyWith(color: AppColors.red)),
            ],
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: aksi),
          ],
        ),
      ),
    );
  }
}

class _MutasiTile extends StatelessWidget {
  const _MutasiTile({required this.t});

  final WalletTransaction t;

  @override
  Widget build(BuildContext context) {
    final masuk = t.amount >= 0;
    return Card(
      child: ListTile(
        dense: true,
        leading: Icon(
          masuk ? Icons.south_west_rounded : Icons.north_east_rounded,
          color: masuk ? AppColors.green : AppColors.red,
        ),
        title: Text(namaDompet(t.walletType)),
        subtitle: Text(
          '${t.note ?? t.type.label} • '
          '${formatTanggalPendek(t.occurredAt)} ${formatJam(t.occurredAt)}',
        ),
        trailing: Text(
          _tanda(t.amount),
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: masuk ? AppColors.green : AppColors.red,
          ),
        ),
      ),
    );
  }
}

class _JumlahDialog extends StatefulWidget {
  const _JumlahDialog({
    required this.judul,
    required this.bantuan,
    required this.aksi,
  });

  final String judul;
  final String bantuan;
  final String aksi;

  @override
  State<_JumlahDialog> createState() => _JumlahDialogState();
}

class _JumlahDialogState extends State<_JumlahDialog> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.judul),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.bantuan),
          const SizedBox(height: 12),
          TextField(
            key: const Key('field_dialog_jumlah'),
            controller: _c,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [RupiahInputFormatter()],
            decoration: const InputDecoration(
              prefixText: 'Rp ',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, parseRupiah(_c.text)),
          child: Text(widget.aksi),
        ),
      ],
    );
  }
}