import 'package:flutter/material.dart';

import '../../models/book.dart';
import '../../services/api_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/common/book_cover.dart';
import '../../widgets/common/error_state.dart';
import '../../widgets/books/book_stock_card.dart';
import '../../widgets/books/book_info_row.dart';

class BookDetailScreen extends StatefulWidget {
  final int? id;
  final String title;
  final String author;
  final String category;
  final String publisher;
  final String year;
  final String description;
  final int stock;

  const BookDetailScreen({
    super.key,
    this.id,
    this.title = '',
    this.author = '',
    this.category = '',
    this.publisher = '',
    this.year = '',
    this.description = '',
    this.stock = 0,
  });

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  Future<Book>? _bookFuture;

  bool _isBorrowing = false;
  int? _currentStock;

  @override
  void initState() {
    super.initState();

    if (widget.id != null) {
      _bookFuture = ApiService.getBook(widget.id!);
    } else {
      _currentStock = widget.stock;
    }
  }

  Future<void> _borrowBook() async {
    if (widget.id == null) {
      _showMessage('ID buku tidak ditemukan.');
      return;
    }

    if (_isBorrowing) return;

    // Gunakan stok dari API yang sudah dimuat.
    final currentStock = _currentStock;

    if (currentStock == null) {
      _showMessage('Data stok buku belum tersedia.');
      return;
    }

    if (currentStock <= 0) {
      _showMessage('Stok buku sudah habis.');
      return;
    }

    setState(() {
      _isBorrowing = true;
    });

    try {
      final userId = await ApiService.getCurrentUserId();

      final now = DateTime.now();
      final dueDate = now.add(const Duration(days: 7));

      await ApiService.createBorrowing(
        userId: userId,
        bookId: widget.id!,
        tanggalPinjam: _formatApiDate(now),
        tanggalJatuhTempo: _formatApiDate(dueDate),
      );

      if (!mounted) return;

      // Kurangi stok lokal setelah server mengonfirmasi transaksi.
      setState(() {
        _currentStock = currentStock - 1;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Buku berhasil dipinjam!'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isBorrowing = false;
        });
      }
    }
  }

  String _formatApiDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _retryLoadBook() {
    if (widget.id == null) return;

    setState(() {
      _currentStock = null;
      _bookFuture = ApiService.getBook(widget.id!);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        title: const Text(
          'Detail Buku',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: _bookFuture == null
          ? _buildDetail(
              title: widget.title,
              author: widget.author,
              category: widget.category,
              publisher: widget.publisher,
              year: widget.year,
              description: widget.description,
              stock: _currentStock ?? widget.stock,
            )
          : FutureBuilder<Book>(
              future: _bookFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                    ),
                  );
                }

                if (snapshot.hasError || !snapshot.hasData) {
                  return ErrorState(
                    message: 'Gagal mengambil detail buku.',
                    onRetry: _retryLoadBook,
                  );
                }

                final book = snapshot.data!;

                // Simpan stok asli dari API sebagai stok awal.
                _currentStock ??= book.stok;

                return _buildDetail(
                  title: book.judul,
                  author: book.penulis,
                  category: book.namaKategori ?? 'Umum',
                  publisher: book.penerbit ?? 'Belum tersedia',
                  year: book.tahunTerbit?.toString() ??
                      'Belum tersedia',
                  description: widget.description,
                  stock: _currentStock ?? book.stok,
                );
              },
            ),
    );
  }

  Widget _buildDetail({
    required String title,
    required String author,
    required String category,
    required String publisher,
    required String year,
    required String description,
    required int stock,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: BookCover(
              bookId: widget.id,
              width: 190,
              height: 255,
              fit: BoxFit.cover,
              iconSize: 90,
              borderRadius: BorderRadius.circular(20),
            ),
          ),

          const SizedBox(height: 25),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              category,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(height: 12),

          Text(
            title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Oleh $author',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'Informasi Buku',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 14),

          BookInfoRow(
            label: 'Penerbit',
            value: publisher,
          ),

          BookInfoRow(
            label: 'Tahun Terbit',
            value: year,
          ),

          BookInfoRow(
            label: 'Kategori',
            value: category,
          ),

          const SizedBox(height: 22),

          BookStockCard(stock: stock),

          const SizedBox(height: 25),

          const Text(
            'Deskripsi Buku',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            description.isNotEmpty
                ? description
                : 'Deskripsi buku belum tersedia.',
            style: const TextStyle(
              fontSize: 13,
              height: 1.7,
              color: AppColors.textSecondary,
            ),
          ),

          const SizedBox(height: 30),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: stock > 0 &&
                      widget.id != null &&
                      !_isBorrowing
                  ? _borrowBook
                  : null,
              icon: _isBorrowing
                  ? const SizedBox(
                      width: 19,
                      height: 19,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.bookmark_add_rounded),
              label: Text(
                _isBorrowing
                    ? 'Memproses Peminjaman...'
                    : stock > 0
                        ? 'Pinjam Buku'
                        : 'Stok Habis',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.border,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
