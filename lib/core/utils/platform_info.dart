import 'package:flutter/material.dart';

import '../../data/models/enums.dart';

/// Nama tampilan platform berdasarkan ID.
String platformName(String id) => switch (id) {
      PlatformIds.maxim => 'Maxim',
      PlatformIds.grab => 'Grab',
      _ => id,
    };

/// Warna penanda platform (hanya untuk membedakan, bukan untung/rugi).
Color platformColor(String id) => switch (id) {
      PlatformIds.maxim => const Color(0xFFF9A825),
      PlatformIds.grab => const Color(0xFF00B14F),
      _ => Colors.blueGrey,
    };