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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DokumentasiProvider>().muat();
    });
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
                        itemCount: provider.daftar.length,
                        itemBuilder: (context, index) {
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
