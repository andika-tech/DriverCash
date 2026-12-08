import 'package:drivercash/data/models/enums.dart';
import 'package:drivercash/data/models/order_input.dart';
import 'package:flutter_test/flutter_test.dart';

OrderInput contoh({
  int kotor = 20000,
  int komisi = 4000,
  int pajak = 500,
  int bonus = 1000,
  int tip = 2000,
  DateTime? waktu,
}) {
  return OrderInput(
    platformId: PlatformIds.maxim,
    orderedAt: waktu ?? DateTime(2026, 12, 9, 8),
    grossFare: kotor,
    commission: komisi,
    tax: pajak,
    bonus: bonus,
    tip: tip,
    paymentMethod: PaymentMethod.cash,
  );
}

void main() {
  final sekarang = DateTime(2026, 12, 9, 12);

  test('Pendapatan bersih sesuai rumus', () {
    expect(contoh().netIncome, 18500);
  });

  test('Data yang benar lolos validasi', () {
    expect(contoh().validate(sekarang: sekarang), isNull);
  });

  test('Ongkos 0 ditolak', () {
    expect(contoh(kotor: 0, komisi: 0, pajak: 0).validate(sekarang: sekarang),
        isNotNull);
  });

  test('Komisi + pajak lebih besar dari ongkos ditolak', () {
    expect(contoh(kotor: 10000, komisi: 9000, pajak: 2000).validate(sekarang: sekarang),
        isNotNull);
  });

  test('Waktu di masa depan ditolak', () {
    expect(contoh(waktu: DateTime(2026, 12, 10)).validate(sekarang: sekarang),
        isNotNull);
  });
}