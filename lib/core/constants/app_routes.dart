/// Alamat (path) semua halaman.
class AppRoutes {
  AppRoutes._();

  static const beranda = '/beranda';
  static const orderan = '/orderan';
  static const laporan = '/laporan';
  static const dompet = '/dompet';
  static const pengaturan = '/pengaturan';

  static const orderBaru = '/orderan/baru';
  static String orderUbah(String id) => '/orderan/ubah/$id';

  static const pengeluaranBaru = '/orderan/pengeluaran/baru';
  static String pengeluaranUbah(String id) => '/orderan/pengeluaran/ubah/$id';
}