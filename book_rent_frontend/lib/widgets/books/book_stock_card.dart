import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';

class BookStockCard extends StatelessWidget {
  final int stock;

  const BookStockCard({
    super.key,
    required this.stock,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.inventory_2_outlined,
            color: AppColors.primary,
            size: 25,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Stok Buku',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Text(
            '$stock tersedia',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: stock > 0
                  ? AppColors.success
                  : AppColors.danger,
            ),
          ),
        ],
      ),
    );
  }
}
