import 'package:sqflite/sqflite.dart';

import '../data/database_helper.dart';
import '../models/foto_dokumentasi.dart';
import '../models/kategori.dart';

class DokumentasiRepository {
  final DatabaseHelper _databaseHelper;

  DokumentasiRepository({DatabaseHelper? databaseHelper})
      : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  Future<Database> get _db => _databaseHelper.database;

  static const String _selectJoin = '''
    SELECT d.*, k.nama AS nama_kategori
    FROM ${DatabaseHelper.tabelDokumentasi} d
    LEFT JOIN ${DatabaseHelper.tabelKategori} k ON d.kategori_id = k.id
  ''';

  Future<List<Kategori>> getAllKategori() async {
    final db = await _db;
    final baris = await db.query(
      DatabaseHelper.tabelKategori,
      orderBy: 'nama ASC',
    );
    return baris.map(Kategori.fromMap).toList();
  }

  Future<void> insert(FotoDokumentasi foto) async {
    final db = await _db;
    await db.insert(
      DatabaseHelper.tabelDokumentasi,
      foto.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<FotoDokumentasi>> getAll({String? kategoriId}) async {
    final db = await _db;
    final baris = kategoriId == null
        ? await db.rawQuery('$_selectJoin ORDER BY d.waktu_ambil DESC')
        : await db.rawQuery(
            '$_selectJoin WHERE d.kategori_id = ? ORDER BY d.waktu_ambil DESC',
            [kategoriId],
          );
    return baris.map(FotoDokumentasi.fromMap).toList();
  }

  Future<FotoDokumentasi?> getById(String id) async {
    final db = await _db;
    final baris = await db.rawQuery(
      '$_selectJoin WHERE d.id = ? LIMIT 1',
      [id],
    );
    if (baris.isEmpty) return null;
    return FotoDokumentasi.fromMap(baris.first);
  }

  Future<void> update(FotoDokumentasi foto) async {
    final db = await _db;
    await db.update(
      DatabaseHelper.tabelDokumentasi,
      foto.toMap(),
      where: 'id = ?',
      whereArgs: [foto.id],
    );
  }

  Future<void> delete(String id) async {
    final db = await _db;
    await db.delete(
      DatabaseHelper.tabelDokumentasi,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<FotoDokumentasi>> search(
    String kataKunci, {
    String? kategoriId,
  }) async {
    final db = await _db;
    final pola = '%$kataKunci%';
    final baris = kategoriId == null
        ? await db.rawQuery(
            '$_selectJoin WHERE d.judul LIKE ? OR d.keterangan LIKE ? '
            'ORDER BY d.waktu_ambil DESC',
            [pola, pola],
          )
        : await db.rawQuery(
            '$_selectJoin WHERE d.kategori_id = ? AND '
            '(d.judul LIKE ? OR d.keterangan LIKE ?) '
            'ORDER BY d.waktu_ambil DESC',
            [kategoriId, pola, pola],
          );
    return baris.map(FotoDokumentasi.fromMap).toList();
  }

  Future<List<FotoDokumentasi>> getAllTerurut({
    bool terbaruDulu = true,
    String? kategoriId,
  }) async {
    final db = await _db;
    final arah = terbaruDulu ? 'DESC' : 'ASC';
    final baris = kategoriId == null
        ? await db.rawQuery('$_selectJoin ORDER BY d.waktu_ambil $arah')
        : await db.rawQuery(
            '$_selectJoin WHERE d.kategori_id = ? ORDER BY d.waktu_ambil $arah',
            [kategoriId],
          );
    return baris.map(FotoDokumentasi.fromMap).toList();
  }

  Future<List<FotoDokumentasi>> getPaginated({
    required int limit,
    required int offset,
    String? kategoriId,
    bool terbaruDulu = true,
  }) async {
    final db = await _db;
    final arah = terbaruDulu ? 'DESC' : 'ASC';
    final baris = kategoriId == null
        ? await db.rawQuery(
            '$_selectJoin ORDER BY d.waktu_ambil $arah LIMIT ? OFFSET ?',
            [limit, offset],
          )
        : await db.rawQuery(
            '$_selectJoin WHERE d.kategori_id = ? '
            'ORDER BY d.waktu_ambil $arah LIMIT ? OFFSET ?',
            [kategoriId, limit, offset],
          );
    return baris.map(FotoDokumentasi.fromMap).toList();
  }

  Future<void> insertBatch(List<FotoDokumentasi> daftar) async {
    final db = await _db;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final foto in daftar) {
        batch.insert(
          DatabaseHelper.tabelDokumentasi,
          foto.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<Map<String, Object?>>> statistikPerKategori() async {
    final db = await _db;
    return db.rawQuery('''
      SELECT COALESCE(k.nama, 'Tanpa Kategori') AS kategori,
             COUNT(d.id) AS jumlah
      FROM ${DatabaseHelper.tabelDokumentasi} d
      LEFT JOIN ${DatabaseHelper.tabelKategori} k ON d.kategori_id = k.id
      GROUP BY d.kategori_id
      ORDER BY jumlah DESC
    ''');
  }
}
