import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/foto_dokumentasi.dart';
import '../models/kategori.dart';
import '../repositories/dokumentasi_repository.dart';

class DokumentasiProvider extends ChangeNotifier {
  final DokumentasiRepository _repository;

  DokumentasiProvider({DokumentasiRepository? repository})
      : _repository = repository ?? DokumentasiRepository();

  List<FotoDokumentasi> _daftar = [];
  List<FotoDokumentasi> get daftar => List.unmodifiable(_daftar);

  List<Kategori> _daftarKategori = [];
  List<Kategori> get daftarKategori => List.unmodifiable(_daftarKategori);

  String? _kategoriTerpilih;
  String? get kategoriTerpilih => _kategoriTerpilih;

  bool _memuat = false;
  bool get memuat => _memuat;

  Future<void> muat() async {
    _memuat = true;
    notifyListeners();
    _daftarKategori = await _repository.getAllKategori();
    _daftar = await _repository.getAll(kategoriId: _kategoriTerpilih);
    _memuat = false;
    notifyListeners();
  }

  Future<void> filterKategori(String? kategoriId) async {
    _kategoriTerpilih = kategoriId;
    await muat();
  }

  Future<void> tambah(FotoDokumentasi foto) async {
    await _repository.insert(foto);
    await muat();
  }

  Future<void> perbarui(FotoDokumentasi foto) async {
    await _repository.update(foto);
    await muat();
  }

  Future<void> hapus(FotoDokumentasi foto) async {
    await _repository.delete(foto.id);
    final daftarPath = <String>{
      foto.pathFoto,
      if (foto.pathPermanen != null) foto.pathPermanen!,
    };
    for (final path in daftarPath) {
      if (path.isEmpty) continue;
      final berkas = File(path);
      if (await berkas.exists()) {
        await berkas.delete();
      }
    }
    await muat();
  }

  Future<void> cari(String kataKunci) async {
    _daftar = kataKunci.trim().isEmpty
        ? await _repository.getAll(kategoriId: _kategoriTerpilih)
        : await _repository.search(
            kataKunci.trim(),
            kategoriId: _kategoriTerpilih,
          );
    notifyListeners();
  }

  Future<void> urutkan({required bool terbaruDulu}) async {
    _daftar = await _repository.getAllTerurut(
      terbaruDulu: terbaruDulu,
      kategoriId: _kategoriTerpilih,
    );
    notifyListeners();
  }

  Future<List<Map<String, Object?>>> ambilStatistikPerKategori() {
    return _repository.statistikPerKategori();
  }

  String _amanCsv(String nilai) {
    if (nilai.contains(',') ||
        nilai.contains('"') ||
        nilai.contains('\n') ||
        nilai.contains('\r')) {
      return '"${nilai.replaceAll('"', '""')}"';
    }
    return nilai;
  }

  Future<String> eksporCsv() async {
    final semua = await _repository.getAll();
    final buffer = StringBuffer();
    buffer.writeln('id,judul,path_foto,path_permanen,keterangan,waktu_ambil');
    for (final f in semua) {
      final kolom = [
        f.id,
        f.judul,
        f.pathFoto,
        f.pathPermanen ?? '',
        f.keterangan,
        f.waktuAmbil.toIso8601String(),
      ].map(_amanCsv).join(',');
      buffer.writeln(kolom);
    }
    final dir = await getApplicationDocumentsDirectory();
    final berkas = File(p.join(dir.path, 'katalog.csv'));
    await berkas.writeAsString(buffer.toString(), flush: true);
    return berkas.path;
  }

  Future<void> imporDataContoh() async {
    final sekarang = DateTime.now();
    await _repository.insertBatch([
      FotoDokumentasi(
        id: 'contoh-1',
        pathFoto: '',
        pathPermanen: null,
        judul: 'Contoh: Gerbang Kampus',
        keterangan: 'Data contoh hasil impor batch',
        waktuAmbil: sekarang,
        kategoriId: 'kat-lapangan',
      ),
      FotoDokumentasi(
        id: 'contoh-2',
        pathFoto: '',
        pathPermanen: null,
        judul: 'Contoh: Ruang Praktikum',
        keterangan: 'Data contoh hasil impor batch',
        waktuAmbil: sekarang.subtract(const Duration(minutes: 5)),
        kategoriId: 'kat-lab',
      ),
    ]);
    await muat();
  }
}
