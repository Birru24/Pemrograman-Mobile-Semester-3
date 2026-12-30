import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/foto_dokumentasi.dart';
import '../models/kategori.dart';
import '../repositories/dokumentasi_repository.dart';
import '../services/kamera_service.dart';
import '../services/penyimpanan_service.dart';

class DokumentasiProvider extends ChangeNotifier {
  final DokumentasiRepository _repository;
  final KameraService _kameraService;
  final PenyimpananService _penyimpananService;

  DokumentasiProvider({
    DokumentasiRepository? repository,
    KameraService? kameraService,
    PenyimpananService? penyimpananService,
  })  : _repository = repository ?? DokumentasiRepository(),
        _kameraService = kameraService ?? KameraService(),
        _penyimpananService = penyimpananService ?? PenyimpananService();

  static const int batasPerHalaman = 10;

  List<FotoDokumentasi> _daftar = [];
  List<FotoDokumentasi> get daftar => List.unmodifiable(_daftar);

  List<Kategori> _daftarKategori = [];
  List<Kategori> get daftarKategori => List.unmodifiable(_daftarKategori);

  String? _kategoriTerpilih;
  String? get kategoriTerpilih => _kategoriTerpilih;

  bool _memuat = false;
  bool get memuat => _memuat;

  String? _pesanError;
  String? get pesanError => _pesanError;

  List<FotoDokumentasi> get daftarFoto => daftar;
  bool get isLoading => _memuat;

  Future<bool> ambilDanSimpanFoto({
    required bool dariKamera,
    String judul = '',
    String keterangan = '',
  }) async {
    _pesanError = null;
    try {
      final pathCache = dariKamera
          ? await _kameraService.ambilDariKamera()
          : await _kameraService.pilihDariGaleri();
      if (pathCache == null) return false;
      final sekarang = DateTime.now();
      final id = sekarang.millisecondsSinceEpoch.toString();
      final pathPermanen =
          await _penyimpananService.salinKePermanen(pathCache, id);
      final foto = FotoDokumentasi(
        id: id,
        pathFoto: pathCache,
        pathPermanen: pathPermanen,
        judul: judul.isEmpty ? 'Dokumentasi $id' : judul,
        keterangan: keterangan,
        waktuAmbil: sekarang,
        kategoriId: _kategoriTerpilih ?? 'kat-umum',
      );
      await tambah(foto);
      return true;
    } catch (e) {
      _pesanError = 'Gagal menyimpan foto: $e';
      notifyListeners();
      return false;
    }
  }

  Future<List<File>> daftarBerkas() => _penyimpananService.daftarBerkas();

  Future<void> hapusBerkasDariPath(String path) async {
    final cocok = _daftar.where((f) => f.pathPermanen == path);
    if (cocok.isNotEmpty) {
      await hapus(cocok.first);
      return;
    }
    await _penyimpananService.hapusBerkas(path);
    notifyListeners();
  }

  bool _sedangMuatLagi = false;
  bool get sedangMuatLagi => _sedangMuatLagi;

  bool _masihAdaData = false;
  bool get masihAdaData => _masihAdaData;

  bool _terbaruDulu = true;
  int _offset = 0;

  Future<void> muat() async {
    _memuat = true;
    _offset = 0;
    notifyListeners();
    _daftarKategori = await _repository.getAllKategori();
    final halaman = await _repository.getPaginated(
      limit: batasPerHalaman,
      offset: _offset,
      kategoriId: _kategoriTerpilih,
      terbaruDulu: _terbaruDulu,
    );
    _daftar = List<FotoDokumentasi>.of(halaman);
    _offset = _daftar.length;
    _masihAdaData = halaman.length == batasPerHalaman;
    _memuat = false;
    notifyListeners();
  }

  Future<void> muatLagi() async {
    if (_sedangMuatLagi || !_masihAdaData) return;
    _sedangMuatLagi = true;
    notifyListeners();
    final halaman = await _repository.getPaginated(
      limit: batasPerHalaman,
      offset: _offset,
      kategoriId: _kategoriTerpilih,
      terbaruDulu: _terbaruDulu,
    );
    _daftar.addAll(halaman);
    _offset = _daftar.length;
    _masihAdaData = halaman.length == batasPerHalaman;
    _sedangMuatLagi = false;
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
    if (kataKunci.trim().isEmpty) {
      await muat();
      return;
    }
    _daftar = await _repository.search(
      kataKunci.trim(),
      kategoriId: _kategoriTerpilih,
    );
    _masihAdaData = false;
    notifyListeners();
  }

  Future<void> urutkan({required bool terbaruDulu}) async {
    _terbaruDulu = terbaruDulu;
    await muat();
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
