class Book {
  final int id;
  final int categoryId;
  final String judul;
  final String penulis;
  final String? penerbit;
  final int? tahunTerbit;
  final int stok;
  final String? namaKategori;
  final String? gambar;

  const Book({
    required this.id,
    required this.categoryId,
    required this.judul,
    required this.penulis,
    this.penerbit,
    this.tahunTerbit,
    required this.stok,
    this.namaKategori,
    this.gambar,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'],
      categoryId: json['category_id'],
      judul: json['judul'] ?? '',
      penulis: json['penulis'] ?? '',
      penerbit: json['penerbit'],
      tahunTerbit: json['tahun_terbit'] == null
          ? null
          : int.tryParse(json['tahun_terbit'].toString()),
      stok: json['stok'] ?? 0,
      namaKategori: json['category']?['nama_kategori'],
      gambar: json['gambar'],
    );
  }

Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'judul': judul,
      'penulis': penulis,
      'penerbit': penerbit,
      'tahun_terbit': tahunTerbit,
      'stok': stok,
      'gambar': gambar,
    };
  }
}
