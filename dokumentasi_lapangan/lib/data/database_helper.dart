import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const String namaDatabase = 'katalog_dokumentasi.db';
  static const String tabelDokumentasi = 'dokumentasi';
  static const String tabelKategori = 'kategori';
  static const int versiDatabase = 3;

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
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _buatTabel,
      onUpgrade: _migrasi,
    );
  }

  Future<void> _buatTabel(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tabelKategori (
        id TEXT PRIMARY KEY,
        nama TEXT NOT NULL
      )
    ''');
    await _isiKategoriBawaan(db);

    await db.execute('''
      CREATE TABLE $tabelDokumentasi (
        id TEXT PRIMARY KEY,
        judul TEXT NOT NULL,
        path_foto TEXT NOT NULL,
        path_permanen TEXT,
        keterangan TEXT,
        waktu_ambil TEXT NOT NULL,
        kategori_id TEXT REFERENCES $tabelKategori(id),
        lokasi TEXT
      )
    ''');
  }

  Future<void> _isiKategoriBawaan(Database db) async {
    const bawaan = [
      {'id': 'kat-umum', 'nama': 'Umum'},
      {'id': 'kat-lapangan', 'nama': 'Lapangan'},
      {'id': 'kat-lab', 'nama': 'Laboratorium'},
    ];
    for (final kat in bawaan) {
      await db.insert(
        tabelKategori,
        kat,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  Future<void> _migrasi(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $tabelKategori (
          id TEXT PRIMARY KEY,
          nama TEXT NOT NULL
        )
      ''');
      await _isiKategoriBawaan(db);
      await db.execute(
        'ALTER TABLE $tabelDokumentasi ADD COLUMN kategori_id TEXT REFERENCES $tabelKategori(id)',
      );
    }
    if (oldVersion < 3) {
      await db.execute(
        'ALTER TABLE $tabelDokumentasi ADD COLUMN lokasi TEXT',
      );
    }
  }
}
