import 'package:flutter/material.dart';

import '../../models/category.dart';
import '../../models/book.dart';
import '../../services/api_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/cards/book_card.dart';
import '../../widgets/common/search_field.dart';
import '../../widgets/common/section_header.dart';
import '../books/book_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Category>> _categoriesFuture;
  late Future<List<Book>> _booksFuture;

  final TextEditingController _searchController =
      TextEditingController();

  int? _selectedCategoryId;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadData() {
    _categoriesFuture = ApiService.getCategories();
    _booksFuture = ApiService.getBooks();
  }

  Future<void> _refreshData() async {
    setState(() {
      _loadData();
    });

    try {
      await Future.wait([
        _categoriesFuture,
        _booksFuture,
      ]);
    } catch (_) {}
  }

  List<Book> _filterBooks(List<Book> books) {
    return books.where((book) {
      final matchesCategory = _selectedCategoryId == null ||
          book.categoryId == _selectedCategoryId;

      final matchesSearch =
          book.judul.toLowerCase().contains(
                _searchQuery.toLowerCase(),
              ) ||
              book.penulis.toLowerCase().contains(
                    _searchQuery.toLowerCase(),
                  );

      return matchesCategory && matchesSearch;
    }).toList();
  }

  void _openBookDetail(Book book) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookDetailScreen(
          id: book.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshData,
          color: AppColors.primary,
          child: FutureBuilder<List<Book>>(
            future: _booksFuture,
            builder: (context, bookSnapshot) {
              if (bookSnapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                  ),
                );
              }

              if (bookSnapshot.hasError) {
                return _buildErrorState();
              }

              final books = bookSnapshot.data ?? [];
              final filteredBooks = _filterBooks(books);

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // HEADER
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        const Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Selamat Datang,',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Book Lover! 👋',
                              style: TextStyle(
                                fontSize: 23,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Icon(
                            Icons.menu_book_rounded,
                            color: AppColors.primary,
                            size: 25,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    // SEARCH
                    SearchField(
                      controller: _searchController,
                      hintText: 'Cari judul atau penulis buku...',
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                    ),

                    const SizedBox(height: 28),

                    // CATEGORIES
                    const SectionHeader(
                      title: 'Kategori Buku',
                      subtitle: 'Temukan buku sesuai minatmu',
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
                            return Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Gagal memuat kategori.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.danger,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: _refreshData,
                                  icon: const Icon(
                                    Icons.refresh_rounded,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            );
                          }

                          final categories = snapshot.data ?? [];

                          return ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              _buildCategory(
                                title: 'Semua',
                                categoryId: null,
                              ),
                              ...categories.map(
                                (category) => _buildCategory(
                                  title: category.namaKategori,
                                  categoryId: category.id,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 28),

                    // BOOK COLLECTION
                    SectionHeader(
                      title: 'Koleksi Buku',
                      subtitle:
                          '${filteredBooks.length} buku ditemukan',
                    ),

                    const SizedBox(height: 15),

                    if (filteredBooks.isEmpty)
                      _buildEmptyState()
                    else
                      SizedBox(
                        height: 245,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: filteredBooks.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(width: 14),
                          itemBuilder: (context, index) {
                            final book = filteredBooks[index];

                            return BookCard(
                              bookId: book.id,
                              title: book.judul,
                              author: book.penulis,
                              category:
                                  book.namaKategori ?? 'Tanpa kategori',
                              imageUrl: book.gambar,
                              onTap: () => _openBookDetail(book),
                            );
                          },
                        ),
                      ),

                    const SizedBox(height: 25),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCategory({
    required String title,
    required int? categoryId,
  }) {
    final isSelected = _selectedCategoryId == categoryId;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategoryId = categoryId;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : AppColors.border,
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected
                ? Colors.white
                : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 35),
      child: const Column(
        children: [
          Icon(
            Icons.menu_book_outlined,
            size: 45,
            color: AppColors.textSecondary,
          ),
          SizedBox(height: 10),
          Text(
            'Buku tidak ditemukan',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Coba gunakan kata kunci atau kategori lain.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 50,
              color: AppColors.danger,
            ),
            const SizedBox(height: 15),
            const Text(
              'Gagal menghubungkan ke server',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Periksa koneksi Laravel API dan coba lagi.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: _refreshData,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
