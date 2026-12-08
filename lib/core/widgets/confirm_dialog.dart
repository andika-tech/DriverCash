import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Dialog konfirmasi hapus. Mengembalikan true jika pengguna menekan "Hapus".
Future<bool> konfirmasiHapus(
  BuildContext context, {
  required String judul,
  required String isi,
}) async {
  final hasil = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(judul),
      content: Text(isi),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.red),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  return hasil ?? false;
}