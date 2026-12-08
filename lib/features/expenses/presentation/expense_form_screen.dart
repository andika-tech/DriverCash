import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/expense_info.dart';
import '../../../core/utils/rupiah_input.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/expense_input.dart';
import '../application/expense_providers.dart';

class ExpenseFormScreen extends ConsumerStatefulWidget {
  const ExpenseFormScreen({super.key, this.expenseId});

  /// Kosong = catat pengeluaran baru. Terisi = ubah yang sudah ada.
  final String? expenseId;

  @override
  ConsumerState<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends ConsumerState<ExpenseFormScreen> {
  final _jumlah = TextEditingController();
  final _keterangan = TextEditingController();
  final _scroll = ScrollController();

  ExpenseCategory _kategori = ExpenseCategory.fuel;

  /// null = tanpa platform.
  String? _platformId;
  DateTime _waktu = DateTime.now();

  bool _memuat = false;
  bool _menyimpan = false;
  bool _tidakDitemukan = false;
  String? _pesanError;

  bool get _modeUbah => widget.expenseId != null;

  @override
  void initState() {
    super.initState();
    _jumlah.addListener(_segarkan);
    if (_modeUbah) {
      _memuat = true;
      _muat();
    }
  }

  @override
  void dispose() {
    _jumlah.dispose();
    _keterangan.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _segarkan() {
    if (mounted) setState(() {});
  }

  Future<void> _muat() async {
    final e =
        await ref.read(expenseRepositoryProvider).getById(widget.expenseId!);
    if (!mounted) return;
    if (e == null) {
      setState(() {
        _memuat = false;
        _tidakDitemukan = true;
      });
      return;
    }
    _jumlah.text = formatAngka(e.amount);
    _keterangan.text = e.description ?? '';
    setState(() {
      _kategori = e.category;
      _platformId = e.platformId;
      _waktu = e.spentAt;
      _memuat = false;
    });
  }

  ExpenseInput _bacaInput() {
    final ket = _keterangan.text.trim();
    return ExpenseInput(
      amount: parseRupiah(_jumlah.text),
      category: _kategori,
      spentAt: _waktu,
      platformId: _platformId,
      description: ket.isEmpty ? null : ket,
    );
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _waktu,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (hasil == null || !mounted) return;
    setState(() {
      _waktu = DateTime(hasil.year, hasil.month, hasil.day, _waktu.hour, _waktu.minute);
    });
  }

  Future<void> _pilihJam() async {
    final hasil = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_waktu),
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (hasil == null || !mounted) return;
    setState(() {
      _waktu = DateTime(_waktu.year, _waktu.month, _waktu.day, hasil.hour, hasil.minute);
    });
  }

  Future<void> _simpan({required bool lagi}) async {
    final input = _bacaInput();
    final error = input.validate();
    if (error != null) {
      setState(() => _pesanError = error);
      return;
    }
    setState(() {
      _menyimpan = true;
      _pesanError = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(expenseControllerProvider)
          .save(input, existingId: widget.expenseId);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _pesanError = 'Gagal menyimpan: $e';
      });
      return;
    }
    if (!mounted) return;
    messenger.showSnackBar(
        const SnackBar(content: Text('Pengeluaran tersimpan.')));
    if (lagi) {
      _kosongkan();
    } else {
      context.pop();
    }
  }

  /// Dipakai oleh "Simpan & Tambah Lagi": kategori dan platform dipertahankan.
  void _kosongkan() {
    _jumlah.clear();
    _keterangan.clear();
    setState(() {
      _waktu = DateTime.now();
      _menyimpan = false;
      _pesanError = null;
    });
    if (_scroll.hasClients) {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _hapus() async {
    final ya = await konfirmasiHapus(
      context,
      judul: 'Hapus pengeluaran?',
      isi: 'Pengeluaran ini akan dihapus permanen dari riwayat dan perhitungan.',
    );
    if (!ya) return;
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(expenseControllerProvider).delete(widget.expenseId!);
    if (!mounted) return;
    messenger
        .showSnackBar(const SnackBar(content: Text('Pengeluaran dihapus.')));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah Pengeluaran' : 'Catat Pengeluaran'),
        actions: [
          if (_modeUbah && !_memuat && !_tidakDitemukan)
            IconButton(
              tooltip: 'Hapus pengeluaran',
              icon: const Icon(Icons.delete_outline),
              onPressed: _menyimpan ? null : _hapus,
            ),
        ],
      ),
      body: _isi(context),
    );
  }

  Widget _judul(String teks) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Text(
        teks,
        style: Theme.of(context)
            .textTheme
            .titleSmall
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _isi(BuildContext context) {
    if (_memuat) return const Center(child: CircularProgressIndicator());
    if (_tidakDitemukan) {
      return const Center(child: Text('Pengeluaran tidak ditemukan.'));
    }

    final tema = Theme.of(context);
    final jumlah = parseRupiah(_jumlah.text);

    return SingleChildScrollView(
      controller: _scroll,
      padding: const EdgeInsets.all(16),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Pengeluaran ini', style: tema.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(
                    formatRupiah(-jumlah),
                    style: tema.textTheme.headlineMedium?.copyWith(
                      color: jumlah > 0 ? AppColors.red : null,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Akan mengurangi laba bersih',
                    style: tema.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          _judul('Jumlah'),
          TextField(
            key: const Key('field_jumlah'),
            controller: _jumlah,
            keyboardType: TextInputType.number,
            inputFormatters: [RupiahInputFormatter()],
            decoration: InputDecoration(
              labelText: 'Jumlah pengeluaran',
              prefixText: 'Rp ',
              filled: true,
              fillColor: Colors.white,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          _judul('Kategori'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final k in ExpenseCategory.values)
                ChoiceChip(
                  avatar: Icon(ikonKategori(k), size: 18),
                  label: Text(k.label),
                  selected: _kategori == k,
                  onSelected: (_) => setState(() => _kategori = k),
                ),
            ],
          ),
          _judul('Waktu'),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pilihTanggal,
                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                  label: Text(formatTanggalPendek(_waktu)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pilihJam,
                  icon: const Icon(Icons.access_time, size: 18),
                  label: Text(formatJam(_waktu)),
                ),
              ),
            ],
          ),
          _judul('Terkait platform (opsional)'),
          SegmentedButton<String?>(
            segments: const [
              ButtonSegment(value: null, label: Text('Tanpa')),
              ButtonSegment(value: PlatformIds.maxim, label: Text('Maxim')),
              ButtonSegment(value: PlatformIds.grab, label: Text('Grab')),
            ],
            selected: {_platformId},
            onSelectionChanged: (s) => setState(() => _platformId = s.first),
          ),
          const SizedBox(height: 4),
          Text(
            'Pengeluaran tanpa platform tetap mengurangi laba bersih total.',
            style: tema.textTheme.bodySmall,
          ),
          _judul('Keterangan (opsional)'),
          TextField(
            key: const Key('field_keterangan'),
            controller: _keterangan,
            maxLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: 'Contoh: Pertalite 5 liter',
              filled: true,
              fillColor: Colors.white,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          if (_pesanError != null) ...[
            const SizedBox(height: 12),
            Text(
              _pesanError!,
              style: tema.textTheme.bodyMedium?.copyWith(color: AppColors.red),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _menyimpan ? null : () => _simpan(lagi: false),
            style:
                FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            child: Text(_menyimpan ? 'Menyimpan...' : 'Simpan'),
          ),
          if (!_modeUbah) ...[
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _menyimpan ? null : () => _simpan(lagi: true),
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52)),
              child: const Text('Simpan & Tambah Lagi'),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}