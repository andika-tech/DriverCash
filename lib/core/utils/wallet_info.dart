import '../../data/models/enums.dart';

/// Nama dompet yang mudah dipahami pengemudi.
String namaDompet(WalletType t) => switch (t) {
      WalletType.maximCredit => 'Maxim (saldo kredit)',
      WalletType.grabDriver => 'Grab (saldo driver)',
      WalletType.cashOnHand => 'Tunai di tangan',
      _ => t.label,
    };