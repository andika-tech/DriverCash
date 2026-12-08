import 'package:flutter/material.dart';

/// Layar sementara untuk setiap tab, akan diganti di fase berikutnya.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.judul,
    required this.ikon,
    required this.keterangan,
  });

  final String judul;
  final IconData ikon;
  final String keterangan;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(judul)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(ikon, size: 72, color: tema.colorScheme.secondary),
              const SizedBox(height: 16),
              Text(
                judul,
                style: tema.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                keterangan,
                textAlign: TextAlign.center,
                style: tema.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}