import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/dokumentasi_provider.dart';
import '../utils/format_ukuran.dart';
import 'detail_foto_screen.dart';

enum UrutanBerkas { terbaru, terlama, terbesar, terkecil }

class DaftarBerkasScreen extends StatefulWidget {
  const DaftarBerkasScreen({super.key});

  @override
  State<DaftarBerkasScreen> createState() => _DaftarBerkasScreenState();
}

class _DaftarBerkasScreenState extends State<DaftarBerkasScreen> {
  late Future<List<(File, int, DateTime)>> _berkasFuture;
  final TextEditingController _cariController = TextEditingController();
  String _kataKunci = '';
  UrutanBerkas _urutan = UrutanBerkas.terbaru;

  @override
  void initState() {
    super.initState();
    _berkasFuture = _muatBerkas();
  }

  @override
  void dispose() {
    _cariController.dispose();
    super.dispose();
  }

  Future<List<(File, int, DateTime)>> _muatBerkas() async {
    final provider = context.read<DokumentasiProvider>();
    final berkas = await provider.daftarBerkas();
    final hasil = <(File, int, DateTime)>[];
    for (final b in berkas) {
      final stat = await b.stat();
      hasil.add((b, stat.size, stat.modified));
    }
    return hasil;
  }

  void _segarkan() {
    setState(() {
      _berkasFuture = _muatBerkas();
    });
  }

  bool _berkasGambar(String path) {
    final p = path.toLowerCase();
    return p.endsWith('.jpg') || p.endsWith('.jpeg') || p.endsWith('.png');
  }

  Future<void> _konfirmasiHapus(File berkas) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Berkas'),
        content: Text('Hapus ${namaBerkas(berkas.path)} dari penyimpanan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (setuju != true || !mounted) return;
    await context.read<DokumentasiProvider>().hapusBerkasDariPath(berkas.path);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Berkas dihapus dari penyimpanan.')),
    );
    _segarkan();
  }

  Future<void> _buatBackup() async {
    final provider = context.read<DokumentasiProvider>();
    final path = await provider.backupCatatan();
    if (!mounted) return;
    final pesan = path != null
        ? 'Backup tersimpan: ${namaBerkas(path)}'
        : (provider.pesanError ?? 'Gagal membuat backup.');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
    if (path != null) _segarkan();
  }

  Future<void> _tampilkanDialogRestore() async {
    final provider = context.read<DokumentasiProvider>();
    final daftarBackup = await provider.daftarBackup();
    if (!mounted) return;
    if (daftarBackup.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada berkas backup JSON.')),
      );
      return;
    }

    final terpilih = await showDialog<File>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Pilih Backup untuk Dipulihkan'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: daftarBackup.length,
            itemBuilder: (_, indeks) {
              final file = daftarBackup[indeks];
              return ListTile(
                leading: const Icon(Icons.history),
                title: Text(namaBerkas(file.path)),
                onTap: () => Navigator.pop(dialogContext, file),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
        ],
      ),
    );
    if (terpilih == null || !mounted) return;

    final berhasil = await provider.pulihkanCatatan(terpilih.path);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          berhasil
              ? 'Catatan berhasil dipulihkan dari ${namaBerkas(terpilih.path)}.'
              : (provider.pesanError ?? 'Gagal memulihkan catatan.'),
        ),
      ),
    );
    _segarkan();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Berkas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.backup),
            tooltip: 'Backup JSON',
            onPressed: _buatBackup,
          ),
          IconButton(
            icon: const Icon(Icons.restore),
            tooltip: 'Restore JSON',
            onPressed: _tampilkanDialogRestore,
          ),
          PopupMenuButton<UrutanBerkas>(
            icon: const Icon(Icons.sort),
            tooltip: 'Urutkan berkas',
            initialValue: _urutan,
            onSelected: (pilihan) => setState(() => _urutan = pilihan),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: UrutanBerkas.terbaru,
                child: Text('Tanggal Terbaru'),
              ),
              PopupMenuItem(
                value: UrutanBerkas.terlama,
                child: Text('Tanggal Terlama'),
              ),
              PopupMenuItem(
                value: UrutanBerkas.terbesar,
                child: Text('Ukuran Terbesar'),
              ),
              PopupMenuItem(
                value: UrutanBerkas.terkecil,
                child: Text('Ukuran Terkecil'),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Segarkan',
            onPressed: _segarkan,
          ),
        ],
      ),
      body: FutureBuilder<List<(File, int, DateTime)>>(
        future: _berkasFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Gagal membaca berkas: ${snapshot.error}'));
          }
          final daftar = snapshot.data ?? [];
          if (daftar.isEmpty) {
            return const Center(
              child: Text('Belum ada berkas di penyimpanan permanen.'),
            );
          }
          final kunci = _kataKunci.trim().toLowerCase();
          final tersaring = List<(File, int, DateTime)>.of(
            kunci.isEmpty
                ? daftar
                : daftar.where(
                    (item) => namaBerkas(item.$1.path)
                        .toLowerCase()
                        .contains(kunci),
                  ),
          );
          switch (_urutan) {
            case UrutanBerkas.terbaru:
              tersaring.sort((a, b) => b.$3.compareTo(a.$3));
            case UrutanBerkas.terlama:
              tersaring.sort((a, b) => a.$3.compareTo(b.$3));
            case UrutanBerkas.terbesar:
              tersaring.sort((a, b) => b.$2.compareTo(a.$2));
            case UrutanBerkas.terkecil:
              tersaring.sort((a, b) => a.$2.compareTo(b.$2));
          }
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  controller: _cariController,
                  decoration: InputDecoration(
                    hintText: 'Cari nama berkas...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _kataKunci.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _cariController.clear();
                              setState(() => _kataKunci = '');
                            },
                          )
                        : null,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (nilai) => setState(() => _kataKunci = nilai),
                ),
              ),
              Expanded(
                child: tersaring.isEmpty
                    ? const Center(
                        child: Text('Tidak ada berkas yang cocok.'),
                      )
                    : ListView.builder(
                        itemCount: tersaring.length,
                        itemBuilder: (context, indeks) {
                          final (berkas, ukuran, diubah) = tersaring[indeks];
                          final gambar = _berkasGambar(berkas.path);
                          return ListTile(
                            leading: gambar
                                ? Image.file(
                                    berkas,
                                    width: 56,
                                    height: 56,
                                    fit: BoxFit.cover,
                                  )
                                : const Icon(Icons.description, size: 40),
                            title: Text(namaBerkas(berkas.path)),
                            subtitle: Text(
                              '${formatUkuran(ukuran)} • ${formatTanggal(diubah)}',
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              tooltip: 'Hapus berkas',
                              onPressed: () => _konfirmasiHapus(berkas),
                            ),
                            onTap: gambar
                                ? () {
                                    final provider =
                                        context.read<DokumentasiProvider>();
                                    final cocok = provider.daftarFoto.where(
                                      (item) => item.pathTampil == berkas.path,
                                    );
                                    if (cocok.isEmpty) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Metadata foto tidak ditemukan.',
                                          ),
                                        ),
                                      );
                                      return;
                                    }
                                    final foto = cocok.first;
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => DetailFotoScreen(
                                          foto: foto,
                                          pathFoto: foto.pathTampil,
                                        ),
                                      ),
                                    );
                                  }
                                : null,
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}