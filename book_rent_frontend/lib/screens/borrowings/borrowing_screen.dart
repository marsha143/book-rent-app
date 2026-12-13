import 'package:flutter/material.dart';

import '../../models/peminjaman.dart';
import '../../services/api_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/common/book_cover.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/error_state.dart';
import '../../widgets/common/section_header.dart';

class BorrowingScreen extends StatefulWidget {
  const BorrowingScreen({super.key});

  @override
  State<BorrowingScreen> createState() => _BorrowingScreenState();
}

class _BorrowingScreenState extends State<BorrowingScreen> {
  List<Peminjaman> _borrowings = [];

  final Set<int> _returningIds = {};

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadBorrowings();
  }

  Future<void> _loadBorrowings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final userId = await ApiService.getCurrentUserId();

      final result = await ApiService.getBorrowings(
        userId: userId,
      );

      if (!mounted) return;

      setState(() {
        _borrowings = result;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error
            .toString()
            .replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshBorrowings() async {
    await _loadBorrowings();
  }

  Future<void> _returnBook(Peminjaman borrowing) async {
    if (_returningIds.contains(borrowing.id)) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Kembalikan Buku?',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          content: Text(
            'Apakah kamu yakin ingin mengembalikan '
            '"${borrowing.namaBuku ?? 'buku ini'}"?',
            style: const TextStyle(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Batal',
                style: TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Ya, Kembalikan'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _returningIds.add(borrowing.id);
    });

    try {
      final userId = await ApiService.getCurrentUserId();

      await ApiService.returnBook(
        borrowingId: borrowing.id,
        userId: userId,
      );

      if (!mounted) return;

      setState(() {
        _borrowings = _borrowings.map((item) {
          if (item.id == borrowing.id) {
            return Peminjaman(
              id: item.id,
              userId: item.userId,
              bookId: item.bookId,
              tanggalPinjam: item.tanggalPinjam,
              tanggalJatuhTempo: item.tanggalJatuhTempo,
              tanggalPengembalian: DateTime.now()
                  .toIso8601String()
                  .split('T')
                  .first,
              status: 'dikembalikan',
              namaBuku: item.namaBuku,
              namaPenulis: item.namaPenulis,
            );
          }

          return item;
        }).toList();

        _returningIds.remove(borrowing.id);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Buku berhasil dikembalikan!'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _returningIds.remove(borrowing.id);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  String _formatDate(String date) {
    if (date.isEmpty) return '-';

    final parsedDate = DateTime.tryParse(date);

    if (parsedDate == null) return date;

    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${parsedDate.day} ${months[parsedDate.month - 1]} ${parsedDate.year}';
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'dipinjam':
        return 'Dipinjam';
      case 'dikembalikan':
        return 'Dikembalikan';
      case 'terlambat':
        return 'Terlambat';
      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'dipinjam':
        return AppColors.primary;
      case 'dikembalikan':
        return AppColors.success;
      case 'terlambat':
        return AppColors.danger;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Peminjaman> currentBorrowings = _borrowings;

    final int borrowedCount = currentBorrowings.where((item) {
      return item.status == 'dipinjam' ||
          item.status == 'terlambat';
    }).length;

    final int returnedCount = currentBorrowings.where((item) {
      return item.status == 'dikembalikan';
    }).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshBorrowings,
          color: AppColors.primary,
          child: _isLoading
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: 250),
                    Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                )
              : _errorMessage != null
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(20),
                      children: [
                        const SizedBox(height: 100),
                        ErrorState(
                          message: _errorMessage!,
                          onRetry: _loadBorrowings,
                        ),
                      ],
                    )
                  : _buildContent(
                      currentBorrowings,
                      borrowedCount,
                      returnedCount,
                    ),
        ),
      ),
    );
  }

  Widget _buildContent(
    List<Peminjaman> borrowings,
    int borrowedCount,
    int returnedCount,
  ) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Peminjaman Saya',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),

        const SizedBox(height: 6),

        const Text(
          'Pantau peminjaman dan riwayat bukumu',
          style: TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),

        const SizedBox(height: 25),

        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                title: 'Dipinjam',
                value: borrowedCount.toString(),
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                title: 'Dikembalikan',
                value: returnedCount.toString(),
                color: AppColors.success,
              ),
            ),
          ],
        ),

        const SizedBox(height: 28),

        SectionHeader(
          title: 'Daftar Peminjaman',
          subtitle: '${borrowings.length} transaksi ditemukan',
        ),

        const SizedBox(height: 16),

        if (borrowings.isEmpty)
          const EmptyState(
            title: 'Belum ada peminjaman',
            message: 'Riwayat peminjamanmu akan muncul di sini.',
            icon: Icons.library_books_outlined,
          )
        else
          ...borrowings.map(
            (borrowing) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _BorrowingCard(
                bookId: borrowing.bookId,
                title: borrowing.namaBuku ??
                    'Buku tidak diketahui',
                author: borrowing.namaPenulis ?? '-',
                date: _formatDate(borrowing.tanggalPinjam),
                dueDate: _formatDate(
                  borrowing.tanggalJatuhTempo,
                ),
                statusLabel: _statusLabel(borrowing.status),
                statusColor: _statusColor(borrowing.status),
                canReturn:
                    borrowing.status == 'dipinjam' ||
                    borrowing.status == 'terlambat',
                isReturning: _returningIds.contains(borrowing.id),
                onReturn: () => _returnBook(borrowing),
              ),
            ),
          ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 16,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _BorrowingCard extends StatelessWidget {
  final int bookId;
  final String title;
  final String author;
  final String date;
  final String dueDate;
  final String statusLabel;
  final Color statusColor;
  final bool canReturn;
  final bool isReturning;
  final VoidCallback onReturn;

  const _BorrowingCard({
    required this.bookId,
    required this.title,
    required this.author,
    required this.date,
    required this.dueDate,
    required this.statusLabel,
    required this.statusColor,
    required this.canReturn,
    required this.isReturning,
    required this.onReturn,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              BookCover(
                bookId: bookId,
                width: 55,
                height: 65,
                fit: BoxFit.cover,
                iconSize: 28,
                borderRadius: BorderRadius.circular(10),
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      author,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),
          const Divider(color: AppColors.border),
          const SizedBox(height: 10),

          _dateRow('Tanggal Pinjam', date),

          const SizedBox(height: 9),

          _dateRow('Jatuh Tempo', dueDate),

          if (canReturn) ...[
            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              height: 43,
              child: ElevatedButton.icon(
                onPressed: isReturning ? null : onReturn,
                icon: isReturning
                    ? const SizedBox(
                        width: 17,
                        height: 17,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.assignment_return_rounded,
                        size: 18,
                      ),
                label: Text(
                  isReturning
                      ? 'Memproses...'
                      : 'Kembalikan Buku',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.border,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _dateRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
