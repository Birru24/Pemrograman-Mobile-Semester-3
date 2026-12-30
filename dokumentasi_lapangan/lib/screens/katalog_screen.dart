import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/dokumentasi_provider.dart';
import 'detail_foto_screen.dart';
import 'statistik_screen.dart';

class KatalogScreen extends StatefulWidget {
  const KatalogScreen({super.key});

  @override
  State<KatalogScreen> createState() => _KatalogScreenState();
}

class _KatalogScreenState extends State<KatalogScreen> {
  bool _terbaruDulu = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_saatGulir);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DokumentasiProvider>().muat();
    });
  }

  void _saatGulir() {
    if (!_scrollController.hasClients) return;
    final posisi = _scrollController.position;
    if (posisi.pixels >= posisi.maxScrollExtent - 120) {
      context.read<DokumentasiProvider>().muatLagi();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_saatGulir);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DokumentasiProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog Dokumentasi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download),
            tooltip: 'Ekspor CSV',
            onPressed: () async {
              try {
                final path = await provider.eksporCsv();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('CSV tersimpan di: $path')),
                );
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Gagal ekspor CSV: $e')),
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: 'Statistik',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StatistikScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.sort),
            tooltip: 'Urutkan',
            onPressed: () {
              _terbaruDulu = !_terbaruDulu;
              provider.urutkan(terbaruDulu: _terbaruDulu);
            },
          ),
          IconButton(
            icon: const Icon(Icons.library_add),
            tooltip: 'Impor data contoh',
            onPressed: () => provider.imporDataContoh(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Cari judul atau keterangan',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: provider.cari,
            ),
          ),
          if (provider.daftarKategori.isNotEmpty)
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('Semua'),
                      selected: provider.kategoriTerpilih == null,
                      onSelected: (_) => provider.filterKategori(null),
                    ),
                  ),
                  for (final kat in provider.daftarKategori)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(kat.nama),
                        selected: provider.kategoriTerpilih == kat.id,
                        onSelected: (_) => provider.filterKategori(kat.id),
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: provider.memuat
                ? const Center(child: CircularProgressIndicator())
                : provider.daftar.isEmpty
                    ? const Center(
                        child: Text('Belum ada data dokumentasi.'))
                    : ListView.builder(
                        controller: _scrollController,
                        itemCount: provider.daftar.length +
                            (provider.masihAdaData ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == provider.daftar.length) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Center(
                                child: provider.sedangMuatLagi
                                    ? const CircularProgressIndicator()
                                    : OutlinedButton(
                                        onPressed: provider.muatLagi,
                                        child: const Text('Muat Lagi'),
                                      ),
                              ),
                            );
                          }
                          final foto = provider.daftar[index];
                          final berkas = File(foto.pathTampil);
                          final labelKategori =
                              foto.namaKategori ?? 'Tanpa Kategori';
                          return ListTile(
                            leading: berkas.existsSync()
                                ? Image.file(
                                    berkas,
                                    width: 56,
                                    height: 56,
                                    fit: BoxFit.cover,
                                  )
                                : const Icon(Icons.image_not_supported,
                                    size: 40),
                            title: Text(foto.judul),
                            subtitle: Text(
                              '[$labelKategori] ${foto.keterangan}\n${foto.waktuAmbil}',
                            ),
                            isThreeLine: true,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailFotoScreen(
                                    foto: foto,
                                    pathFoto: foto.pathTampil,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
