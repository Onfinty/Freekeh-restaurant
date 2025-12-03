// lib/screens/favorites_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:freekeh/core/app_theme.dart';
import 'package:freekeh/models/product.dart';
import 'package:freekeh/providers/cart_provider.dart';
import 'package:freekeh/widgets/product_card.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    final favoriteProducts =
        mockProducts.where((p) => favorites.contains(p.id)).toList();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: const Text(
          'المفضلة',
          style: TextStyle(
            fontFamily: 'ReemKufi',
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: favoriteProducts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 120,
                    color: Colors.grey[300],
                  ).animate().scale(duration: 600.ms),
                  const SizedBox(height: 24),
                  Text(
                    'لا توجد مفضلات',
                    style: TextStyle(
                      fontFamily: 'ReemKufi',
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[600],
                    ),
                  ).animate().fadeIn(delay: 200.ms),
                  const SizedBox(height: 12),
                  Text(
                    'أضف منتجاتك المفضلة هنا',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[500],
                    ),
                  ).animate().fadeIn(delay: 400.ms),
                ],
              ),
            )
          : Column(
              children: [
                // عدد المفضلات
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.primary, AppTheme.primaryDark],
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.favorite,
                        color: Colors.white,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'لديك ${favoriteProducts.length} منتج مفضل',
                        style: const TextStyle(
                          fontFamily: 'ReemKufi',
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn().slideY(begin: -0.3),

                // قائمة المفضلات
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: StaggeredGrid.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      children: favoriteProducts
                          .asMap()
                          .entries
                          .map((entry) => ProductCard(product: entry.value)
                              .animate()
                              .fadeIn(delay: (entry.key * 100).ms)
                              .scale(begin: const Offset(0.8, 0.8)))
                          .toList(),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}