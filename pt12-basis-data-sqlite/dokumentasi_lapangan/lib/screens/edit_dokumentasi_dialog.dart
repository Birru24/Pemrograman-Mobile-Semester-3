import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/foto_dokumentasi.dart';
import '../providers/dokumentasi_provider.dart';

class EditDokumentasiDialog extends StatefulWidget {
  final FotoDokumentasi foto;
  const EditDokumentasiDialog({super.key, required this.foto});

  @override
  State<EditDokumentasiDialog> createState() =>
      _EditDokumentasiDialogState();
}

class _EditDokumentasiDialogState extends State<EditDokumentasiDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judul;
  late final TextEditingController _keterangan;
  late final TextEditingController _lokasi;
  String? _kategoriId;

  @override
  void initState() {
    super.initState();
    _judul = TextEditingController(text: widget.foto.judul);
    _keterangan =
        TextEditingController(text: widget.foto.keterangan);
    _lokasi = TextEditingController(text: widget.foto.lokasi);
    _kategoriId = widget.foto.kategoriId;
  }

  @override
  void dispose() {
    _judul.dispose();
    _keterangan.dispose();
    _lokasi.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final daftarKategori = context.read<DokumentasiProvider>().daftarKategori;
    return AlertDialog(
      title: const Text('Edit Dokumentasi'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _judul,
                decoration: const InputDecoration(labelText: 'Judul'),
                validator: (nilai) {
                  if (nilai == null || nilai.trim().length < 3) {
                    return 'Judul minimal 3 karakter';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _keterangan,
                decoration:
                    const InputDecoration(labelText: 'Keterangan'),
                maxLines: 3,
              ),
              TextFormField(
                controller: _lokasi,
                decoration: const InputDecoration(labelText: 'Lokasi'),
              ),
              if (daftarKategori.isNotEmpty)
                DropdownButtonFormField<String>(
                  initialValue: _kategoriId,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: [
                    for (final kat in daftarKategori)
                      DropdownMenuItem(
                        value: kat.id,
                        child: Text(kat.nama),
                      ),
                  ],
                  onChanged: (nilai) => setState(() => _kategoriId = nilai),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (!_formKey.currentState!.validate()) return;
            final hasil = widget.foto.copyWith(
              judul: _judul.text.trim(),
              keterangan: _keterangan.text.trim(),
              lokasi: _lokasi.text.trim(),
              kategoriId: _kategoriId,
            );
            await context
                .read<DokumentasiProvider>()
                .perbarui(hasil);
            if (context.mounted) Navigator.pop(context);
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}