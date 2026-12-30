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

  @override
  void initState() {
    super.initState();
    _judul = TextEditingController(text: widget.foto.judul);
    _keterangan =
        TextEditingController(text: widget.foto.keterangan);
  }

  @override
  void dispose() {
    _judul.dispose();
    _keterangan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Dokumentasi'),
      content: Form(
        key: _formKey,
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
          ],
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