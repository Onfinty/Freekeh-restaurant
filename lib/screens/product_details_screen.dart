// lib/screens/product_details_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freekeh/core/app_theme.dart';
import 'package:freekeh/models/product.dart';
import 'package:freekeh/providers/cart_provider.dart';
import 'package:go_router/go_router.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  final Product product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  int quantity = 1;
  final List<ProductAddon> selectedAddons = [];
  final TextEditingController notesController = TextEditingController();

  @override
  void dispose() {
    notesController.dispose();
    super.dispose();
  }

  void toggleAddon(ProductAddon addon) {
    setState(() {
      if (selectedAddons.contains(addon)) {
        selectedAddons.remove(addon);
      } else {
        selectedAddons.add(addon);
      }
    });
  }

  double getTotalPrice() {
    double addonsPrice =
        selectedAddons.fold(0, (sum, addon) => sum + addon.price);
    return (widget.product.price + addonsPrice) * quantity;
  }

  void addToCart() {
    final cartItem = CartItem(
      product: widget.product,
      quantity: quantity,
      selectedAddons: List.from(selectedAddons),
      specialInstructions: notesController.text.isEmpty ? null : notesController.text,
    );

    ref.read(cartProvider.notifier).addToCart(cartItem);

    // إظهار رسالة تأكيد
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'تمت الإضافة إلى السلة ✓',
          style: TextStyle(fontFamily: 'ReemKufi'),
          textAlign: TextAlign.center,
        ),
        backgroundColor: AppTheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        duration: const Duration(seconds: 2),
      ),
    );

    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final isFavorite = ref.watch(favoritesProvider).contains(widget.product.id);

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          // App Bar مع الصورة
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: AppTheme.primary,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back, color: AppTheme.primary),
              ),
              onPressed: () => context.pop(),
            ),
            actions: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? Colors.red : AppTheme.primary,
                  ),
                ),
                onPressed: () {
                  ref.read(favoritesProvider.notifier).toggleFavorite(widget.product.id);
                },
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'product-${widget.product.id}',
                child: Image.asset(
                  widget.product.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: AppTheme.primaryLight,
                      child: const Icon(
                        Icons.restaurant,
                        size: 100,
                        color: AppTheme.primary,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          // المحتوى
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // اسم المنتج والسعر
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.product.title,
                                style: const TextStyle(
                                  fontFamily: 'ReemKufi',
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.onPrimaryContainer,
                                ),
                              ).animate().fadeIn().slideX(begin: -0.2),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.star, color: Colors.amber, size: 20),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${widget.product.rating}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '(${widget.product.reviewCount} تقييم)',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ).animate().fadeIn(delay: 100.ms),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryLight,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontFamily: 'ReemKufi',
                                color: AppTheme.primary,
                              ),
                              children: [
                                TextSpan(
                                  text: '${widget.product.price.toInt()}',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const TextSpan(
                                  text: ' ج.م',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ).animate().scale(delay: 200.ms),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // معلومات إضافية
                    Row(
                      children: [
                        _buildInfoChip(
                          Icons.access_time,
                          '${widget.product.preparationTime} دقيقة',
                        ),
                        const SizedBox(width: 12),
                        _buildInfoChip(
                          Icons.category_outlined,
                          widget.product.category,
                        ),
                      ],
                    ).animate().fadeIn(delay: 300.ms),

                    const SizedBox(height: 24),

                    // الوصف
                    const Text(
                      'الوصف',
                      style: TextStyle(
                        fontFamily: 'ReemKufi',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.onPrimaryContainer,
                      ),
                    ).animate().fadeIn(delay: 400.ms),
                    const SizedBox(height: 8),
                    Text(
                      widget.product.description,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey[700],
                        height: 1.6,
                      ),
                    ).animate().fadeIn(delay: 500.ms),

                    const SizedBox(height: 24),

                    // المكونات
                    const Text(
                      'المكونات',
                      style: TextStyle(
                        fontFamily: 'ReemKufi',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.onPrimaryContainer,
                      ),
                    ).animate().fadeIn(delay: 600.ms),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.product.ingredients
                          .map((ingredient) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryLight,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: AppTheme.primary.withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Text(
                                  ingredient,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ))
                          .toList(),
                    ).animate().fadeIn(delay: 700.ms),

                    const SizedBox(height: 24),

                    // الإضافات
                    const Text(
                      'أضف إلى طلبك',
                      style: TextStyle(
                        fontFamily: 'ReemKufi',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.onPrimaryContainer,
                      ),
                    ).animate().fadeIn(delay: 800.ms),
                    const SizedBox(height: 12),

                    // المشروبات
                    _buildAddonSection(
                      'مشروبات',
                      Icons.local_drink,
                      AddonType.drink,
                    ),
                    const SizedBox(height: 16),

                    // الصلصات
                    _buildAddonSection(
                      'صلصات',
                      Icons.water_drop,
                      AddonType.sauce,
                    ),
                    const SizedBox(height: 16),

                    // أطباق جانبية
                    _buildAddonSection(
                      'أطباق جانبية',
                      Icons.restaurant_menu,
                      AddonType.side,
                    ),
                    const SizedBox(height: 16),

                    // إضافات أخرى
                    _buildAddonSection(
                      'إضافات',
                      Icons.add_circle_outline,
                      AddonType.extra,
                    ),

                    const SizedBox(height: 24),

                    // ملاحظات خاصة
                    const Text(
                      'ملاحظات خاصة (اختياري)',
                      style: TextStyle(
                        fontFamily: 'ReemKufi',
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.onPrimaryContainer,
                      ),
                    ).animate().fadeIn(delay: 900.ms),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notesController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'مثال: بدون بصل، إضافة ليمون...',
                        filled: true,
                        fillColor: AppTheme.primaryLight.withValues(alpha: 0.3),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.all(16),
                      ),
                    ).animate().fadeIn(delay: 1000.ms),

                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      // شريط الإضافة للسلة
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              // تحكم الكمية
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove, color: AppTheme.primary),
                      onPressed: quantity > 1
                          ? () => setState(() => quantity--)
                          : null,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '$quantity',
                        style: const TextStyle(
                          fontFamily: 'ReemKufi',
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, color: AppTheme.primary),
                      onPressed: () => setState(() => quantity++),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),

              // زر الإضافة
              Expanded(
                child: ElevatedButton(
                  onPressed: addToCart,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'إضافة للسلة',
                        style: TextStyle(
                          fontFamily: 'ReemKufi',
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${getTotalPrice().toInt()} ج.م',
                        style: const TextStyle(
                          fontFamily: 'ReemKufi',
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ).animate().slideY(begin: 0.5, duration: 400.ms),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.primaryLight.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: AppTheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddonSection(String title, IconData icon, AddonType type) {
    final addons = availableAddons.where((a) => a.type == type).toList();
    if (addons.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: AppTheme.primary, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'ReemKufi',
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: addons.map((addon) {
            final isSelected = selectedAddons.contains(addon);
            return GestureDetector(
              onTap: () => toggleAddon(addon),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.primary : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.primary,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSelected)
                      const Icon(
                        Icons.check_circle,
                        color: Colors.white,
                        size: 16,
                      ),
                    if (isSelected) const SizedBox(width: 6),
                    Text(
                      addon.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : AppTheme.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '+${addon.price.toInt()} ج.م',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isSelected
                            ? Colors.white.withValues(alpha: 0.9)
                            : AppTheme.primary.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}