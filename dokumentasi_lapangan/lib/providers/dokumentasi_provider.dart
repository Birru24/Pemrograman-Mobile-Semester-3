import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/foto_dokumentasi.dart';
import '../repositories/dokumentasi_repository.dart';

class DokumentasiProvider extends ChangeNotifier {
  final DokumentasiRepository _repository;

  DokumentasiProvider({DokumentasiRepository? repository})
      : _repository = repository ?? DokumentasiRepository();

  List<FotoDokumentasi> _daftar = [];
  List<FotoDokumentasi> get daftar => List.unmodifiable(_daftar);

  bool _memuat = false;
  bool get memuat => _memuat;

  Future<void> muat() async {
    _memuat = true;
    notifyListeners();
    _daftar = await _repository.getAll();
    _memuat = false;
    notifyListeners();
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
    // Hapus berkas pathFoto dan pathPermanen (bila ada dan berbeda).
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
        ? await _repository.getAll()
        : await _repository.search(kataKunci.trim());
    notifyListeners();
  }

  Future<void> urutkan({required bool terbaruDulu}) async {
    _daftar =
        await _repository.getAllTerurut(terbaruDulu: terbaruDulu);
    notifyListeners();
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
      ),
      FotoDokumentasi(
        id: 'contoh-2',
        pathFoto: '',
        pathPermanen: null,
        judul: 'Contoh: Ruang Praktikum',
        keterangan: 'Data contoh hasil impor batch',
        waktuAmbil: sekarang.subtract(const Duration(minutes: 5)),
      ),
    ]);
    await muat();
  }
}