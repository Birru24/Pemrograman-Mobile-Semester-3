import 'package:sqflite/sqflite.dart';

import '../data/database_helper.dart';
import '../models/foto_dokumentasi.dart';

class DokumentasiRepository {
  final DatabaseHelper _databaseHelper;

  DokumentasiRepository({DatabaseHelper? databaseHelper})
      : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  Future<Database> get _db => _databaseHelper.database;

  Future<void> insert(FotoDokumentasi foto) async {
    final db = await _db;
    await db.insert(
      DatabaseHelper.tabelDokumentasi,
      foto.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<FotoDokumentasi>> getAll() async {
    final db = await _db;
    final baris = await db.query(
      DatabaseHelper.tabelDokumentasi,
      orderBy: 'waktu_ambil DESC',
    );
    return baris.map(FotoDokumentasi.fromMap).toList();
  }

  Future<FotoDokumentasi?> getById(String id) async {
    final db = await _db;
    final baris = await db.query(
      DatabaseHelper.tabelDokumentasi,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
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

    Future<List<FotoDokumentasi>> search(String kataKunci) async {
    final db = await _db;
    final pola = '%$kataKunci%';
    final baris = await db.query(
      DatabaseHelper.tabelDokumentasi,
      where: 'judul LIKE ? OR keterangan LIKE ?',
      whereArgs: [pola, pola],
      orderBy: 'waktu_ambil DESC',
    );
    return baris.map(FotoDokumentasi.fromMap).toList();
  }

  Future<List<FotoDokumentasi>> getAllTerurut(
      {bool terbaruDulu = true}) async {
    final db = await _db;
    final baris = await db.query(
      DatabaseHelper.tabelDokumentasi,
      orderBy: terbaruDulu ? 'waktu_ambil DESC' : 'waktu_ambil ASC',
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
}