import 'dart:math';

final Random _acak = Random();

/// Membuat ID teks yang unik, contoh: "mq3k8x1a2b-0f3a9c1".
/// Gabungan waktu (mikrodetik) + angka acak, jadi aman dipakai
/// untuk backup/restore tanpa bentrok.
String newId() {
  final waktu = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  final acak = _acak.nextInt(1 << 32).toRadixString(36).padLeft(7, '0');
  return '$waktu-$acak';
}