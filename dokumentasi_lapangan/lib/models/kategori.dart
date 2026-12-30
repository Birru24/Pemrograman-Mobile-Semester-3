class Kategori {
  final String id;
  final String nama;

  const Kategori({
    required this.id,
    required this.nama,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'nama': nama,
      };

  factory Kategori.fromMap(Map<String, Object?> map) {
    return Kategori(
      id: map['id'] as String,
      nama: map['nama'] as String,
    );
  }
}
