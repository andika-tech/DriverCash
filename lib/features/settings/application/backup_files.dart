import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../data/backup/backup_service.dart';

/// Semua urusan file/HP (folder, menu bagikan, pemilih file) ada di sini,
/// terpisah dari logika data agar mudah diganti jika paketnya berubah.
class BackupFiles {
  BackupFiles._();

  /// Contoh: drivercash_backup_20261209_0830.json
  static String namaFile(DateTime t, {String prefix = 'drivercash_backup'}) {
    String d2(int n) => n.toString().padLeft(2, '0');
    return '${prefix}_${t.year}${d2(t.month)}${d2(t.day)}_${d2(t.hour)}${d2(t.minute)}.json';
  }

  /// Menulis ke folder pribadi aplikasi.
  static Future<File> tulis(String isi, String nama) async {
    final dasar = await getApplicationDocumentsDirectory();
    final folder = Directory('${dasar.path}/backups');
    await folder.create(recursive: true);
    final file = File('${folder.path}/$nama');
    await file.writeAsString(isi, flush: true);
    return file;
  }

  /// Membuka menu bagikan Android (Drive, WhatsApp, email, dll).
  static Future<void> bagikan(File file) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'Backup DriverCash',
        text: 'Backup data DriverCash',
      ),
    );
  }

  /// Memilih satu file dan mengembalikan isinya sebagai teks (null jika dibatalkan).
  static Future<String?> pilihFileTeks() async {
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    try {
      final bytes = await file.readAsBytes();
      return utf8.decode(bytes);
    } on FormatException {
      throw BackupException('File tidak bisa dibaca sebagai teks.');
    }
  }
}