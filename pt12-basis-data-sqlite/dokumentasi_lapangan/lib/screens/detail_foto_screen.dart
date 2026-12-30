import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/foto_dokumentasi.dart';
import '../providers/dokumentasi_provider.dart';
import '../utils/format_ukuran.dart';
import 'edit_dokumentasi_dialog.dart';

class DetailFotoScreen extends StatelessWidget {
  final FotoDokumentasi foto;
  final String pathFoto;

  const DetailFotoScreen({
    super.key,
    required this.foto,
    required this.pathFoto,
  });

  @override
  Widget build(BuildContext context) {
    final berkas = File(pathFoto);
    return Scaffold(
      appBar: AppBar(
        title: Text(foto.judul),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => showDialog(
              context: context,
              builder: (_) => EditDokumentasiDialog(foto: foto),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              await context.read<DokumentasiProvider>().hapus(foto);
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: InteractiveViewer(
              child: Image.file(
                berkas,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Center(
                  child: Text('Berkas foto tidak ditemukan di penyimpanan.'),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (foto.keterangan.isNotEmpty) Text(foto.keterangan),
                if (foto.lokasi.isNotEmpty) Text('Lokasi: ${foto.lokasi}'),
                Text('Diambil: ${formatTanggal(foto.waktuAmbil)}'),
                const SizedBox(height: 8),
                Text(
                  'Path: $pathFoto',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}