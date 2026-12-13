import 'package:flutter/material.dart';

import '../../models/book.dart';
import '../../models/category.dart';
import '../../services/api_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/cards/book_card.dart';
import '../../widgets/books/category_filter.dart';
import '../../widgets/common/search_field.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/error_state.dart';
import 'book_detail_screen.dart';

class BookListScreen extends StatefulWidget {
  const BookListScreen({super.key});

  @override
  State<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends State<BookListScreen> {
  late Future<List<Book>> _booksFuture;
  late Future<List<Category>> _categoriesFuture;

  final TextEditingController _searchController =
      TextEditingController();

  int? _selectedCategoryId;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _categoriesFuture = ApiService.getCategories();
    _loadBooks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadBooks() {
    _booksFuture = ApiService.getBooks(
      categoryId: _selectedCategoryId,
      search: _searchQuery,
    );
  }

  void _selectCategory(int? categoryId) {
    setState(() {
      _selectedCategoryId = categoryId;
      _loadBooks();
    });
  }

  void _searchBooks(String value) {
    setState(() {
      _searchQuery = value;
      _loadBooks();
    });
  }

  Future<void> _refreshData() async {
    setState(() {
      _categoriesFuture = ApiService.getCategories();
      _loadBooks();
    });

    await Future.wait([
      _categoriesFuture,
      _booksFuture,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Katalog Buku',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  'Temukan bacaan favoritmu',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: 24),

                SearchField(
                  controller: _searchController,
                  onChanged: _searchBooks,
                  hintText: 'Cari judul atau penulis buku...',
                ),

                const SizedBox(height: 25),

                const Text(
                  'Kategori',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),

                const SizedBox(height: 14),

                SizedBox(
                  height: 43,
                  child: FutureBuilder<List<Category>>(
                    future: _categoriesFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        );
                      }

                      if (snapshot.hasError) {
                        return const Center(
                          child: Text(
                            'Gagal memuat kategori.',
                            style: TextStyle(
                              color: AppColors.danger,
                              fontSize: 12,
                            ),
                          ),
                        );
                      }

                      final categories = snapshot.data ?? [];

                      return CategoryFilter(
                        categories: categories,
                        selectedCategoryId: _selectedCategoryId,
                        onCategorySelected: _selectCategory,
                      );
                    },
                  ),
                ),

                const SizedBox(height: 28),

                SectionHeader(
                  title: _selectedCategoryId == null
                      ? 'Semua Buku'
                      : 'Buku Berdasarkan Kategori',
                  subtitle: 'Jelajahi koleksi perpustakaan',
                ),

                const SizedBox(height: 18),

                FutureBuilder<List<Book>>(
                  future: _booksFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 70),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return ErrorState(
                        message: 'Gagal mengambil data buku.',
                        onRetry: () {
                          setState(() {
                            _loadBooks();
                          });
                        },
                      );
                    }

                    final books = snapshot.data ?? [];

                    if (books.isEmpty) {
                      return const EmptyState(
                        title: 'Buku tidak ditemukan',
                        message:
                            'Coba pilih kategori atau kata kunci lain.',
                      );
                    }

                    return GridView.builder(
                      shrinkWrap: true,
                      physics:
                          const NeverScrollableScrollPhysics(),
                      itemCount: books.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        mainAxisExtent: 245,
                      ),
                      itemBuilder: (context, index) {
                        final book = books[index];

                        return BookCard(
                          bookId: book.id,
                          title: book.judul,
                          author: book.penulis,
                          category: book.namaKategori ?? 'Umum',
                          imageUrl: book.gambar,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    BookDetailScreen(
                                  id: book.id,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
