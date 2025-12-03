// lib/screens/favorites_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onfinty_store/constants/app_constants.dart';
import 'package:onfinty_store/providers/favorites_provider.dart';
import 'package:onfinty_store/widgets/product_card.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);

    return Scaffold(
      backgroundColor: AppConstants.darkBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          'Favorites',
          style: GoogleFonts.orbitron(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
        actions: favorites.isNotEmpty
            ? [
                IconButton(
                  icon: const Icon(Icons.delete_sweep),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        backgroundColor: AppConstants.darkBg,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusLarge,
                          ),
                        ),
                        title: Text(
                          'Clear All Favorites?',
                          style: AppConstants.headlineMedium(context),
                        ),
                        content: Text(
                          'Remove all items from your favorites?',
                          style: AppConstants.bodyMedium(context),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              'Cancel',
                              style: AppConstants.labelLarge(
                                context,
                              ).copyWith(color: AppConstants.textSecondary),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              ref.read(favoritesProvider.notifier).clearAll();
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusSmall,
                                ),
                              ),
                            ),
                            child: Text(
                              'Clear All',
                              style: AppConstants.labelLarge(context).copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ]
            : null,
      ),
      body: favorites.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.pink.withOpacity(0.1),
                        ),
                        child: const Icon(
                          Icons.favorite_outline,
                          size: 80,
                          color: Colors.pink,
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 600.ms)
                      .scale(
                        begin: const Offset(0.5, 0.5),
                        curve: Curves.elasticOut,
                      ),
                  const SizedBox(height: 24),
                  Text(
                        'No Favorites Yet',
                        style: GoogleFonts.orbitron(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      )
                      .animate(delay: 200.ms)
                      .fadeIn(duration: 600.ms)
                      .slideY(begin: 0.3, end: 0),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 48),
                    child: Text(
                      'Start adding items to your wishlist',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppConstants.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ).animate(delay: 400.ms).fadeIn(duration: 600.ms),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                        onPressed: () => context.go('/home'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.pink,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: Text(
                          'Explore Products',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      )
                      .animate(delay: 600.ms)
                      .fadeIn(duration: 600.ms)
                      .slideY(begin: 0.3, end: 0),
                ],
              ),
            )
          : SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.all(AppConstants.spacing20),
                    child: Text(
                      '${favorites.length} ${favorites.length == 1 ? 'Item' : 'Items'}',
                      style: AppConstants.titleLarge(context).copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppConstants.primaryViolet,
                      ),
                    ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.2, end: 0),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppConstants.spacing20,
                      ),
                      child: StaggeredGrid.count(
                        crossAxisCount: AppConstants.getGridCrossAxisCount(
                          context,
                        ),
                        mainAxisSpacing: AppConstants.spacing16,
                        crossAxisSpacing: AppConstants.spacing16,
                        children: favorites.asMap().entries.map((entry) {
                          final index = entry.key;
                          final product = entry.value;
                          return StaggeredGridTile.fit(
                            crossAxisCellCount:
                                product.id == '1' || product.id == '4' ? 2 : 1,
                            child:
                                ProductCard(
                                      product: product,
                                      isLoading: false,
                                      onTap: () => context.push(
                                        '/product/${product.id}',
                                        extra: product,
                                      ),
                                    )
                                    .animate(delay: (index * 100).ms)
                                    .fadeIn(duration: 600.ms)
                                    .slideY(begin: 0.2, end: 0),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
