import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/rupiah_input.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/order_input.dart';
import '../application/order_providers.dart';

class OrderFormScreen extends ConsumerStatefulWidget {
  const OrderFormScreen({super.key, this.orderId});

  /// Kosong = catat orderan baru. Terisi = ubah orderan yang sudah ada.
  final String? orderId;

  @override
  ConsumerState<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends ConsumerState<OrderFormScreen> {
  final _ongkos = TextEditingController();
  final _komisi = TextEditingController();
  final _pajak = TextEditingController();
  final _bonus = TextEditingController();
  final _tip = TextEditingController();
  final _catatan = TextEditingController();
  final _scroll = ScrollController();

  String _platformId = PlatformIds.maxim;
  PaymentMethod _metode = PaymentMethod.cash;
  DateTime _waktu = DateTime.now();

  bool _memuat = false;
  bool _menyimpan = false;
  bool _tidakDitemukan = false;
  String? _pesanError;

  bool get _modeUbah => widget.orderId != null;

  List<TextEditingController> get _kolomUang =>
      [_ongkos, _komisi, _pajak, _bonus, _tip];

  @override
  void initState() {
    super.initState();
    for (final c in _kolomUang) {
      c.addListener(_segarkan);
    }
    if (_modeUbah) {
      _memuat = true;
      _muat();
    }
  }

  @override
  void dispose() {
    for (final c in _kolomUang) {
      c.dispose();
    }
    _catatan.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _segarkan() {
    if (mounted) setState(() {});
  }

  String _teks(int v) => v == 0 ? '' : formatAngka(v);

  Future<void> _muat() async {
    final o = await ref.read(orderRepositoryProvider).getById(widget.orderId!);
    if (!mounted) return;
    if (o == null) {
      setState(() {
        _memuat = false;
        _tidakDitemukan = true;
      });
      return;
    }
    _ongkos.text = _teks(o.grossFare);
    _komisi.text = _teks(o.commission);
    _pajak.text = _teks(o.tax);
    _bonus.text = _teks(o.bonus);
    _tip.text = _teks(o.tip);
    _catatan.text = o.notes ?? '';
    setState(() {
      _platformId = o.platformId;
      _waktu = o.orderedAt;
      _metode = o.paymentMethod;
      _memuat = false;
    });
  }

  OrderInput _bacaInput() {
    final catatan = _catatan.text.trim();
    return OrderInput(
      platformId: _platformId,
      orderedAt: _waktu,
      grossFare: parseRupiah(_ongkos.text),
      commission: parseRupiah(_komisi.text),
      tax: parseRupiah(_pajak.text),
      bonus: parseRupiah(_bonus.text),
      tip: parseRupiah(_tip.text),
      paymentMethod: _metode,
      notes: catatan.isEmpty ? null : catatan,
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
          .read(orderControllerProvider)
          .save(input, existingId: widget.orderId);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _pesanError = 'Gagal menyimpan: $e';
      });
      return;
    }
    if (!mounted) return;
    messenger.showSnackBar(const SnackBar(content: Text('Orderan tersimpan.')));
    if (lagi) {
      _kosongkan();
    } else {
      context.pop();
    }
  }

  /// Dipakai oleh "Simpan & Tambah Lagi": platform dan metode bayar dipertahankan.
  void _kosongkan() {
    for (final c in _kolomUang) {
      c.clear();
    }
    _catatan.clear();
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
      judul: 'Hapus orderan?',
      isi: 'Orderan ini akan dihapus permanen dari riwayat dan perhitungan.',
    );
    if (!ya) return;
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(orderControllerProvider).delete(widget.orderId!);
    if (!mounted) return;
    messenger.showSnackBar(const SnackBar(content: Text('Orderan dihapus.')));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah Orderan' : 'Catat Orderan'),
        actions: [
          if (_modeUbah && !_memuat && !_tidakDitemukan)
            IconButton(
              tooltip: 'Hapus orderan',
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

  Widget _uang(
    String label,
    TextEditingController c, {
    required Key fieldKey,
    String? bantuan,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        key: fieldKey,
        controller: c,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        inputFormatters: [RupiahInputFormatter()],
        decoration: InputDecoration(
          labelText: label,
          prefixText: 'Rp ',
          helperText: bantuan,
          helperMaxLines: 3,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _isi(BuildContext context) {
    if (_memuat) return const Center(child: CircularProgressIndicator());
    if (_tidakDitemukan) {
      return const Center(child: Text('Orderan tidak ditemukan.'));
    }

    final tema = Theme.of(context);
    final bersih = _bacaInput().netIncome;
    final warna = bersih >= 0 ? AppColors.green : AppColors.red;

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
                  Text('Pendapatan bersih orderan ini',
                      style: tema.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(
                    formatRupiah(bersih),
                    style: tema.textTheme.headlineMedium?.copyWith(
                      color: warna,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Ongkos jasa - komisi - pajak + bonus + tip',
                    style: tema.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          _judul('Platform'),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: PlatformIds.maxim, label: Text('Maxim')),
              ButtonSegment(value: PlatformIds.grab, label: Text('Grab')),
            ],
            selected: {_platformId},
            onSelectionChanged: (s) => setState(() => _platformId = s.first),
          ),
          _judul('Waktu orderan'),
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
          _judul('Pendapatan'),
          _uang(
            'Ongkos jasa',
            _ongkos,
            fieldKey: const Key('field_ongkos'),
            bantuan: 'Isi ongkos jasa saja. Uang makanan/belanja dari '
                'pelanggan jangan dimasukkan.',
          ),
          _uang('Komisi platform', _komisi,
              fieldKey: const Key('field_komisi')),
          _uang(
            'Pajak',
            _pajak,
            fieldKey: const Key('field_pajak'),
            bantuan: 'Isi hanya jika pajak dipotong terpisah dari komisi. '
                'Jika sudah termasuk komisi, isi 0 agar tidak terpotong dua kali.',
          ),
          _uang('Bonus', _bonus, fieldKey: const Key('field_bonus')),
          _uang('Tip', _tip, fieldKey: const Key('field_tip')),
          _judul('Metode pembayaran pelanggan'),
          SegmentedButton<PaymentMethod>(
            segments: [
              for (final m in PaymentMethod.values)
                ButtonSegment(value: m, label: Text(m.label)),
            ],
            selected: {_metode},
            onSelectionChanged: (s) => setState(() => _metode = s.first),
          ),
          _judul('Catatan (opsional)'),
          TextField(
            key: const Key('field_catatan'),
            controller: _catatan,
            maxLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: 'Contoh: antar makanan, jarak jauh',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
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
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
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