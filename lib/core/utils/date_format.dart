import 'date_utils.dart';

const _namaHari = [
  'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu',
];
const _namaBulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// Contoh: "9 Des 2026"
String formatTanggalPendek(DateTime t) =>
    '${t.day} ${_namaBulan[t.month - 1]} ${t.year}';

/// Contoh: "Rabu, 9 Des 2026"
String formatTanggal(DateTime t) =>
    '${_namaHari[t.weekday - 1]}, ${formatTanggalPendek(t)}';

/// Contoh: "08:05" (24 jam)
String formatJam(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// "Hari ini", "Kemarin", atau tanggal lengkap.
String labelHari(DateTime t, {DateTime? sekarang}) {
  final now = sekarang ?? DateTime.now();
  final hari = awalHari(t);
  final hariIni = awalHari(now);
  if (hari == hariIni) return 'Hari ini';
  if (hari == DateTime(hariIni.year, hariIni.month, hariIni.day - 1)) {
    return 'Kemarin';
  }
  return formatTanggal(t);
}