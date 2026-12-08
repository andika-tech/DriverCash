import 'package:drivercash/core/utils/rupiah_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parseRupiah membaca angka dari teks berformat', () {
    expect(parseRupiah('1.250.000'), 1250000);
    expect(parseRupiah('Rp 20.000'), 20000);
    expect(parseRupiah(''), 0);
  });

  test('Formatter memberi titik ribuan saat mengetik', () {
    final hasil = RupiahInputFormatter().formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: '20000'),
    );
    expect(hasil.text, '20.000');
  });

  test('Formatter membuang huruf dan simbol', () {
    final hasil = RupiahInputFormatter().formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: 'Rp 1a2b3'),
    );
    expect(hasil.text, '123');
  });

  test('Formatter mengosongkan teks jika tidak ada angka', () {
    final hasil = RupiahInputFormatter().formatEditUpdate(
      const TextEditingValue(text: '5'),
      const TextEditingValue(text: ''),
    );
    expect(hasil.text, '');
  });
}
