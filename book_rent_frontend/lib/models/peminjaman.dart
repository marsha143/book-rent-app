class Peminjaman {
  final int id;
  final int userId;
  final int bookId;
  final String tanggalPinjam;
  final String tanggalJatuhTempo;
  final String? tanggalPengembalian;
  final String status;


  final String? namaBuku;
  final String? namaPenulis;

  const Peminjaman({
    required this.id,
    required this.userId,
    required this.bookId,
    required this.tanggalPinjam,
    required this.tanggalJatuhTempo,
    this.tanggalPengembalian,
    required this.status,
    this.namaBuku,
    this.namaPenulis,
  });

  factory Peminjaman.fromJson(Map<String, dynamic> json) {
    return Peminjaman(
      id: json['id'],
      userId: json['user_id'],
      bookId: json['book_id'],
      tanggalPinjam: json['tanggal_pinjam'] ?? '',
      tanggalJatuhTempo: json['tanggal_jatuh_tempo'] ?? '',
      tanggalPengembalian: json['tanggal_pengembalian'],
      status: json['status'] ?? 'dipinjam',
      namaBuku: json['book']?['judul'],
      namaPenulis: json['book']?['penulis'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'book_id': bookId,
      'tanggal_pinjam': tanggalPinjam,
      'tanggal_jatuh_tempo': tanggalJatuhTempo,
      'tanggal_pengembalian': tanggalPengembalian,
      'status': status,
    };
  }
}
