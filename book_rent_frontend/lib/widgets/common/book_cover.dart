import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

class BookCover extends StatelessWidget {
  final int? bookId;
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double iconSize;
  final BorderRadius borderRadius;

  const BookCover({
    super.key,
    required this.bookId,
    this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.iconSize = 48,
    this.borderRadius = BorderRadius.zero,
  });

  @override
  Widget build(BuildContext context) {
    final String? resolvedImageUrl = bookId != null
        ? 'http://127.0.0.1:8000/api/books/$bookId/cover'
        : (imageUrl != null && imageUrl!.isNotEmpty ? imageUrl : null);

    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        width: width,
        height: height,
        color: AppColors.primaryLight,
        child: resolvedImageUrl != null
            ? Image.network(
                resolvedImageUrl,
                width: width,
                height: height,
                fit: fit,
                errorBuilder: (_, __, ___) => _buildPlaceholder(),
              )
            : _buildPlaceholder(),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Center(
      child: Icon(
        Icons.menu_book_rounded,
        size: iconSize,
        color: AppColors.primary,
      ),
    );
  }
}