class FotoDokumentasi {
  final String id;
  final String pathFoto;
  final String? pathPermanen;
  final String judul;
  final String keterangan;
  final DateTime waktuAmbil;

  const FotoDokumentasi({
    required this.id,
    required this.pathFoto,
    this.pathPermanen,
    required this.judul,
    this.keterangan = '',
    required this.waktuAmbil,
  });

  /// Path yang ditampilkan UI: utamakan berkas permanen.
  String get pathTampil => pathPermanen ?? pathFoto;

  FotoDokumentasi copyWith({
    String? pathPermanen,
    String? judul,
    String? keterangan,
  }) {
    return FotoDokumentasi(
      id: id,
      pathFoto: pathFoto,
      pathPermanen: pathPermanen ?? this.pathPermanen,
      judul: judul ?? this.judul,
      keterangan: keterangan ?? this.keterangan,
      waktuAmbil: waktuAmbil,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'pathFoto': pathFoto,
        'pathPermanen': pathPermanen,
        'judul': judul,
        'keterangan': keterangan,
        'waktuAmbil': waktuAmbil.toIso8601String(),
      };

  factory FotoDokumentasi.fromJson(Map<String, dynamic> json) {
    return FotoDokumentasi(
      id: json['id'] as String,
      pathFoto: json['pathFoto'] as String,
      pathPermanen: json['pathPermanen'] as String?,
      judul: json['judul'] as String,
      keterangan: (json['keterangan'] as String?) ?? '',
      waktuAmbil: DateTime.parse(json['waktuAmbil'] as String),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'judul': judul,
      'path_foto': pathFoto,
      'path_permanen': pathPermanen,
      'keterangan': keterangan,
      'waktu_ambil': waktuAmbil.toIso8601String(),
    };
  }

  factory FotoDokumentasi.fromMap(Map<String, Object?> map) {
    return FotoDokumentasi(
      id: map['id'] as String,
      judul: map['judul'] as String,
      pathFoto: map['path_foto'] as String,
      pathPermanen: map['path_permanen'] as String?,
      keterangan: (map['keterangan'] as String?) ?? '',
      waktuAmbil: DateTime.parse(map['waktu_ambil'] as String),
    );
  }
}