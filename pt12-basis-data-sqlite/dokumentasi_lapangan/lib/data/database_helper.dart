import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const String namaDatabase = 'katalog_dokumentasi.db';
  static const String tabelDokumentasi = 'dokumentasi';
  static const int versiDatabase = 1;

  Database? _database;

  Future<Database> get database async {
    _database ??= await _bukaDatabase();
    return _database!;
  }

  Future<Database> _bukaDatabase() async {
    final direktori = await getDatabasesPath();
    final path = join(direktori, namaDatabase);
    return openDatabase(
      path,
      version: versiDatabase,
      onCreate: _buatTabel,
      onUpgrade: _migrasi,
    );
  }

  Future<void> _buatTabel(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tabelDokumentasi (
        id TEXT PRIMARY KEY,
        judul TEXT NOT NULL,
        path_foto TEXT NOT NULL,
        path_permanen TEXT,
        keterangan TEXT,
        waktu_ambil TEXT NOT NULL
      )
    ''');
  }

  Future<void> _migrasi(Database db, int oldVersion, int newVersion) async {
    // Kerangka migrasi: dijalankan bila versiDatabase dinaikkan.
    // Contoh untuk versi 2 (dilatih pada Latihan 3):
    // if (oldVersion < 2) {
    //   await db.execute(
    //       'ALTER TABLE $tabelDokumentasi ADD COLUMN lokasi TEXT');
    // }
  }
}