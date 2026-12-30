import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/dokumentasi_provider.dart';
import 'screens/katalog_screen.dart';

void main() {
  runApp(const DokumentasiLapanganApp());
}

class DokumentasiLapanganApp extends StatelessWidget {
  const DokumentasiLapanganApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DokumentasiProvider(),
      child: MaterialApp(
        title: 'Katalog Dokumentasi Lapangan',
        theme: ThemeData(
          colorSchemeSeed: Colors.teal,
          useMaterial3: true,
        ),
        home: const KatalogScreen(),
      ),
    );
  }
}