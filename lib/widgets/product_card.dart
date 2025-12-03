// lib/widgets/product_card.dart

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freekeh/core/app_theme.dart';
import 'package:freekeh/models/product.dart';
import 'package:freekeh/providers/cart_provider.dart';
import 'package:go_router/go_router.dart';

class ProductCard extends ConsumerWidget {
  final Product product;
  final bool isLoading;

  const ProductCard({
    super.key,
    required this.product,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref.watch(favoritesProvider).contains(product.id);

    return GestureDetector(
      onTap: () {
        context.push('/product-details', extra: product);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppTheme.onPrimaryContainer.withValues(alpha: 0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // الصورة مع الشارات
            Flexible(
              flex: 0,
              child: Stack(
                children: [
                  Hero(
                    tag: 'product-${product.id}',
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                      child: _buildProductImage(context),
                    ),
                  ),
                
                  // شارة "الأكثر طلباً"
                  if (product.isPopular)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.local_fire_department,
                              color: Colors.white,
                              size: 12,
                            ),
                            SizedBox(width: 3),
                            Text(
                              'الأكثر طلباً',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ).animate().fadeIn().slideX(begin: 0.3),

                  // زر المفضلة
                  Positioned(
                    top: 8,
                    left: 8,
                    child: GestureDetector(
                      onTap: () {
                        ref.read(favoritesProvider.notifier).toggleFavorite(product.id);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? Colors.red : AppTheme.primary,
                          size: 18,
                        ),
                      ),
                    ),
                  ).animate().scale(delay: 200.ms),
                ],
              ),
            ),

            // معلومات المنتج
            Flexible(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // اسم المنتج
                    Text(
                      product.title,
                      style: const TextStyle(
                        fontFamily: 'ReemKufi',
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.onPrimaryContainer,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),

                    // التقييم
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          color: Colors.amber,
                          size: 14,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          product.rating.toString(),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '(${product.reviewCount})',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // السعر وزر الإضافة
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // السعر
                        Flexible(
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontFamily: 'ReemKufi',
                                color: AppTheme.primary,
                              ),
                              children: [
                                TextSpan(
                                  text: '${product.price.toInt()}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const TextSpan(
                                  text: ' ج.م',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // زر الإضافة السريعة
                        Container(
                          decoration: BoxDecoration(
                            color: AppTheme.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () {
                                context.push('/product-details', extra: product);
                              },
                              child: const Padding(
                                padding: EdgeInsets.all(6),
                                child: Icon(
                                  Icons.add,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                        ).animate().scale(delay: 300.ms),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.2, duration: 400.ms, curve: Curves.easeOut);
  }

  Widget _buildProductImage(BuildContext context) {
    // إذا كان رابط الصورة يبدأ بـ http/https، استخدم Image.network
    if (product.imageUrl.startsWith('http://') || 
        product.imageUrl.startsWith('https://')) {
      return Image.network(
        product.imageUrl,
        height: MediaQuery.of(context).size.height * 0.19,
        width: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            height: MediaQuery.of(context).size.height * 0.19,
            color: AppTheme.primaryLight,
            child: Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                    : null,
                color: AppTheme.primary,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          print('Error loading product image: $error');
          return Container(
            height: MediaQuery.of(context).size.height * 0.19,
            color: AppTheme.primaryLight,
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.restaurant,
                  size: 40,
                  color: AppTheme.primary,
                ),
                SizedBox(height: 4),
                Text(
                  'صورة غير متاحة',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppTheme.primary,
                  ),
                ),
              ],
            ),
          );
        },
      );
    }
    
    return Image.asset(
      product.imageUrl,
      height: MediaQuery.of(context).size.height * 0.19,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.19,
          color: AppTheme.primaryLight,
          child: const Icon(
            Icons.restaurant,
            size: 50,
            color: AppTheme.primary,
          ),
        );
      },
    );
  }
}