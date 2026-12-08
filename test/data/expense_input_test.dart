import 'package:drivercash/data/models/enums.dart';
import 'package:drivercash/data/models/expense_input.dart';
import 'package:flutter_test/flutter_test.dart';

ExpenseInput contoh({int jumlah = 25000, DateTime? waktu}) {
  return ExpenseInput(
    amount: jumlah,
    category: ExpenseCategory.fuel,
    spentAt: waktu ?? DateTime(2026, 12, 9, 8),
  );
}

void main() {
  final sekarang = DateTime(2026, 12, 9, 12);

  test('Data yang benar lolos validasi', () {
    expect(contoh().validate(sekarang: sekarang), isNull);
  });

  test('Jumlah 0 ditolak', () {
    expect(contoh(jumlah: 0).validate(sekarang: sekarang), isNotNull);
  });

  test('Waktu di masa depan ditolak', () {
    expect(contoh(waktu: DateTime(2026, 12, 10)).validate(sekarang: sekarang),
        isNotNull);
  });
}