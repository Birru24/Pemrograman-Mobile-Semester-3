import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/dokumentasi_provider.dart';

class StatistikScreen extends StatelessWidget {
  const StatistikScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final future =
        context.read<DokumentasiProvider>().ambilStatistikPerKategori();
    return Scaffold(
      appBar: AppBar(title: const Text('Statistik Dokumentasi')),
      body: FutureBuilder<List<Map<String, Object?>>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Gagal memuat statistik: ${snapshot.error}'),
            );
          }
          final data = snapshot.data ?? [];
          if (data.isEmpty) {
            return const Center(child: Text('Belum ada data dokumentasi.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: data.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (_, indeks) {
              final baris = data[indeks];
              final nama = (baris['kategori'] as String?) ?? 'Tanpa Kategori';
              final jumlah = (baris['jumlah'] as int?) ?? 0;
              return ListTile(
                leading: const Icon(Icons.label_outline),
                title: Text(nama),
                trailing: Chip(label: Text('$jumlah foto')),
              );
            },
          );
        },
      ),
    );
  }
}
