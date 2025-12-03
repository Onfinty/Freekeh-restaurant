// lib/widgets/product_card.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onfinty_store/constants/app_constants.dart';
import 'package:onfinty_store/models/product.dart';
import 'package:onfinty_store/providers/favorites_provider.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ProductCard extends ConsumerWidget {
  final Product product;
  final bool isLoading;
  final VoidCallback? onTap;

  const ProductCard({
    super.key,
    required this.product,
    this.isLoading = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // FIX: Watch the provider directly to get reactive updates
    final favorites = ref.watch(favoritesProvider);
    final isFavorite = favorites.any((p) => p.id == product.id);

    return Skeletonizer(
      enabled: isLoading,
      child: GestureDetector(
        onTap: onTap,
        child:
            Card(
                  elevation: 4,
                  shadowColor: AppConstants.primaryViolet.withOpacity(0.3),
                  color: AppConstants.getCardColor(context),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Image section with fixed height
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                            child: CachedNetworkImage(
                              imageUrl: product.imageUrl,
                              height: 200,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              memCacheWidth: 400,
                              memCacheHeight: 400,
                              maxHeightDiskCache: 400,
                              maxWidthDiskCache: 400,
                              placeholder: (_, __) => Container(
                                height: 200,
                                color: Colors.white10,
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: AppConstants.primaryViolet,
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                              errorWidget: (_, __, ___) => Container(
                                height: 200,
                                color: Colors.white10,
                                child: const Icon(
                                  Icons.image_not_supported,
                                  color: Colors.white24,
                                  size: 50,
                                ),
                              ),
                            ),
                          ),

                          // Gradient overlay for better badge visibility
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              height: 80,
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(20),
                                ),
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black.withOpacity(0.3),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // NEW badge with animation
                          if (product.isNew)
                            Positioned(
                              top: 12,
                              left: 12,
                              child:
                                  Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          gradient:
                                              AppConstants.primaryGradient,
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppConstants.primaryViolet
                                                  .withOpacity(0.4),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Text(
                                          "NEW",
                                          style: GoogleFonts.poppins(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      )
                                      .animate(
                                        onPlay: (controller) =>
                                            controller.repeat(),
                                      )
                                      .shimmer(
                                        duration: 2000.ms,
                                        delay: 1000.ms,
                                      ),
                            ),

                          // Enhanced Favorite button
                          Positioned(
                            top: 12,
                            right: 12,
                            child:
                                Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: () {
                                          ref
                                              .read(favoritesProvider.notifier)
                                              .toggleFavorite(product);

                                           HapticFeedback.lightImpact();

                                          // Show snackbar
                                         // Show snackbar
                          ScaffoldMessenger.of(context).clearSnackBars();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isFavorite ? Icons.heart_broken : Icons.favorite,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 12),
                                  Flexible(
                                    child: Text(
                                      isFavorite 
                                          ? 'Removed from favorites' 
                                          : 'Added to favorites',
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              duration: const Duration(milliseconds: 1500),
                              backgroundColor: isFavorite 
                                  ? Colors.orange.shade700
                                  : AppConstants.primaryViolet,
                              behavior: SnackBarBehavior.floating,
                              margin: const EdgeInsets.all(16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(25),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isFavorite 
                                ? Colors.red.withOpacity(0.9)
                                : Colors.black54,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: isFavorite 
                                    ? Colors.red.withOpacity(0.4)
                                    : Colors.black.withOpacity(0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    )
                        .animate(
                          key: ValueKey(isFavorite),
                        )
                        .scale(
                          duration: 200.ms,
                          curve: Curves.easeOutBack,
                        )
                        .then()
                        .shake(hz: 4, curve: Curves.easeInOut),
                  ),
                ],
              ),
                      // Content section with proper spacing
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Product title
                            Text(
                              product.title,
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppConstants.getTextColor(context),
                                height: 1.4,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 10),

                            // Rating with better styling
                            Row(
                              children: [
                                Flexible(
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: List.generate(5, (index) {
                                      if (index < product.rating.floor()) {
                                        return const Padding(
                                          padding: EdgeInsets.only(right: 2),
                                          child: Icon(
                                            Icons.star,
                                            color: Colors.amber,
                                            size: 14,
                                          ),
                                        );
                                      } else if (index < product.rating) {
                                        return const Padding(
                                          padding: EdgeInsets.only(right: 2),
                                          child: Icon(
                                            Icons.star_half,
                                            color: Colors.amber,
                                            size: 14,
                                          ),
                                        );
                                      } else {
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            right: 2,
                                          ),
                                          child: Icon(
                                            Icons.star_border,
                                            color: Colors.grey.shade400,
                                            size: 14,
                                          ),
                                        );
                                      }
                                    }),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  product.rating.toStringAsFixed(1),
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppConstants.getSecondaryTextColor(
                                      context,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Price with better emphasis
                            Row(
                              children: [
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          AppConstants.primaryViolet
                                              .withOpacity(0.15),
                                          AppConstants.primaryViolet
                                              .withOpacity(0.05),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: AppConstants.primaryViolet
                                            .withOpacity(0.2),
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      AppConstants.formatPrice(product.price),
                                      style: GoogleFonts.robotoMono(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                        color: AppConstants.primaryViolet,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
                .animate()
                .fadeIn(duration: 400.ms)
                .slideY(begin: 0.1, end: 0, duration: 400.ms),
      ),
    );
  }
}
