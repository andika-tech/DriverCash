import 'package:intl/intl.dart';

final NumberFormat _formatAngka = NumberFormat.decimalPattern('id_ID');

/// Mengubah bilangan bulat Rupiah menjadi teks, contoh: 1250000 -> "Rp 1.250.000".
/// Uang selalu disimpan sebagai int (bukan double) agar tidak ada
/// kesalahan pembulatan.
String formatRupiah(int jumlah) {
  final negatif = jumlah < 0;
  final teks = _formatAngka.format(jumlah.abs());
  return '${negatif ? '-' : ''}Rp $teks';
}