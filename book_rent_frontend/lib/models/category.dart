class Category {
  final int id;
  final String namaKategori;
  final String? deskripsi;

  const Category({
    required this.id,
    required this.namaKategori,
    this.deskripsi,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      namaKategori: json['nama_kategori'] ?? '',
      deskripsi: json['deskripsi'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_kategori': namaKategori,
      'deskripsi': deskripsi,
    };
  }
}
