import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

final NumberFormat _angka = NumberFormat.decimalPattern('id_ID');

/// Maksimal 12 digit (sampai ratusan miliar) agar tidak melebihi batas int.
const int _maksDigit = 12;

/// 1250000 -> "1.250.000" (tanpa "Rp").
String formatAngka(int n) => _angka.format(n);

/// "Rp 1.250.000" / "1.250.000" / "" -> 1250000 / 1250000 / 0.
int parseRupiah(String teks) {
  final digit = teks.replaceAll(RegExp(r'[^0-9]'), '');
  if (digit.isEmpty) return 0;
  final aman =
      digit.length > _maksDigit ? digit.substring(0, _maksDigit) : digit;
  return int.parse(aman);
}

/// Hanya menerima angka dan otomatis memberi titik ribuan saat mengetik.
class RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final adaDigit = newValue.text.contains(RegExp(r'[0-9]'));
    if (!adaDigit) return const TextEditingValue();
    final teks = formatAngka(parseRupiah(newValue.text));
    return TextEditingValue(
      text: teks,
      selection: TextSelection.collapsed(offset: teks.length),
    );
  }
}