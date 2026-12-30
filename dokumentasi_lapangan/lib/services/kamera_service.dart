import 'package:image_picker/image_picker.dart';

/// Service akses kamera dan galeri perangkat.
class KameraService {
  final ImagePicker _picker = ImagePicker();

  static const double lebarKompres = 1280;
  static const int kualitasKompres = 70;

  /// Mengambil foto baru dari kamera perangkat.
  Future<String?> ambilDariKamera({bool kompres = true}) async {
    final XFile? hasil = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: kompres ? lebarKompres : null,
      imageQuality: kompres ? kualitasKompres : null,
    );
    return hasil?.path;
  }

  /// Memilih foto yang sudah ada dari galeri perangkat.
  Future<String?> pilihDariGaleri({bool kompres = true}) async {
    final XFile? hasil = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: kompres ? lebarKompres : null,
      imageQuality: kompres ? kualitasKompres : null,
    );
    return hasil?.path;
  }
}
