// lib/screens/product_details_screen.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onfinty_store/constants/app_constants.dart';
import 'package:onfinty_store/models/product.dart';
import 'package:onfinty_store/providers/cart_state.dart';
import 'package:onfinty_store/providers/favorites_provider.dart';
import 'package:onfinty_store/widgets/recommended_horizontal_list.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  final Product product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  int _selectedColorIndex = 0;
  
  final List<Color> _availableColors = [
    const Color(0xFF7C3AED),
    const Color(0xFF1F2937),
    const Color(0xFF06B6D4),
    const Color(0xFFEC4899),
  ];

  void _addToCart() {
    ref.read(cartProvider.notifier).addItem(widget.product);

    if (!mounted) return;

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                "Added to cart successfully",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        duration: const Duration(milliseconds: 1500),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void _toggleFavorite() {
    ref.read(favoritesProvider.notifier).toggleFavorite(widget.product);

    if (!mounted) return;

    final favorites = ref.read(favoritesProvider);
    final isFavorite = favorites.any((p) => p.id == widget.product.id);

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isFavorite ? Icons.favorite : Icons.heart_broken,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                isFavorite ? 'Added to favorites' : 'Removed from favorites',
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
            ? AppConstants.primaryViolet
            : Colors.orange.shade700,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final itemCount = ref.watch(itemCountProvider);
    final favorites = ref.watch(favoritesProvider);
    final isFavorite = favorites.any((p) => p.id == widget.product.id);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    final imageHeight = screenHeight * (isTablet ? 0.45 : 0.4);

    return Scaffold(
      backgroundColor: AppConstants.getBackgroundColor(context),
      body: CustomScrollView(
        slivers: [
          // App Bar with Image Background
          SliverAppBar(
            expandedHeight: imageHeight,
            pinned: true,
            backgroundColor: AppConstants.getCardColor(context),
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => context.pop(),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              // Cart Badge
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Stack(
                  children: [
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => context.go("/cart"),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: const Icon(
                            Icons.shopping_cart_outlined,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    if (itemCount > 0)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          child: Text(
                            itemCount > 99 ? '99+' : '$itemCount',
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ).animate().scale(duration: 300.ms, curve: Curves.elasticOut),
                      ),
                  ],
                ),
              ),

              // Favorite button
              Padding(
                padding: const EdgeInsets.only(right: 8.0, top: 8, bottom: 8),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _toggleFavorite,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isFavorite
                            ? Colors.red.withOpacity(0.9)
                            : Colors.black.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                )
                    .animate(key: ValueKey(isFavorite))
                    .scale(duration: 200.ms, curve: Curves.easeOutBack)
                    .then()
                    .shake(hz: 4, curve: Curves.easeInOut),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'product-${widget.product.id}',
                    child: CachedNetworkImage(
                      imageUrl: widget.product.imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: isDark ? Colors.white10 : Colors.grey[200],
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppConstants.primaryViolet,
                            strokeWidth: 2,
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: isDark ? Colors.white10 : Colors.grey[200],
                        child: Icon(
                          Icons.error,
                          color: isDark ? Colors.white54 : Colors.grey[400],
                          size: 50,
                        ),
                      ),
                    ),
                  ),
                  // Gradient overlay
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 150,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            AppConstants.getBackgroundColor(context).withOpacity(0.8),
                            AppConstants.getBackgroundColor(context),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppConstants.responsiveSpacing(
                  context,
                  AppConstants.spacing20,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  
                  // Category Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppConstants.primaryViolet.withOpacity(0.2),
                          AppConstants.primaryViolet.withOpacity(0.1),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppConstants.primaryViolet.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.category_outlined,
                          size: 14,
                          color: AppConstants.primaryViolet,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "Electronics",
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppConstants.primaryViolet,
                          ),
                        ),
                      ],
                    ),
                  ).animate(delay: 100.ms).fadeIn().slideX(begin: -0.2, end: 0),
                  
                  const SizedBox(height: 16),

                  // Title
                  Text(
                    widget.product.title,
                    style: GoogleFonts.poppins(
                      fontSize: isTablet ? 32 : 26,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.getTextColor(context),
                      height: 1.3,
                    ),
                  ).animate(delay: 200.ms).fadeIn(duration: 600.ms).slideX(begin: -0.3, end: 0),
                  
                  const SizedBox(height: 16),

                  // Rating and Reviews
                  Row(
                    children: [
                      ...List.generate(5, (index) {
                        if (index < widget.product.rating.floor()) {
                          return const Padding(
                            padding: EdgeInsets.only(right: 2),
                            child: Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 20,
                            ),
                          );
                        } else if (index < widget.product.rating) {
                          return const Padding(
                            padding: EdgeInsets.only(right: 2),
                            child: Icon(
                              Icons.star_half,
                              color: Colors.amber,
                              size: 20,
                            ),
                          );
                        } else {
                          return Padding(
                            padding: const EdgeInsets.only(right: 2),
                            child: Icon(
                              Icons.star_border,
                              color: Colors.grey.shade400,
                              size: 20,
                            ),
                          );
                        }
                      }),
                      const SizedBox(width: 8),
                      Text(
                        widget.product.rating.toStringAsFixed(1),
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.getTextColor(context),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "(342 reviews)",
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppConstants.getSecondaryTextColor(context),
                        ),
                      ),
                    ],
                  ).animate(delay: 300.ms).fadeIn().slideX(begin: -0.2, end: 0),
                  
                  const SizedBox(height: 24),

                  // Price Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppConstants.primaryViolet.withOpacity(0.15),
                          AppConstants.primaryViolet.withOpacity(0.05),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppConstants.primaryViolet.withOpacity(0.3),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Price",
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: AppConstants.getSecondaryTextColor(context),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              AppConstants.formatPrice(widget.product.price),
                              style: GoogleFonts.robotoMono(
                                fontSize: isTablet ? 36 : 32,
                                fontWeight: FontWeight.bold,
                                color: AppConstants.primaryViolet,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.green.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.local_shipping_outlined,
                                size: 16,
                                color: Colors.green.shade700,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                "Free Shipping",
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ).animate(delay: 400.ms).fadeIn().scale(),
                  
                  const SizedBox(height: 32),

                  // Color Selector
                  Text(
                    "Available Colors",
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.getTextColor(context),
                    ),
                  ).animate(delay: 500.ms).fadeIn(),
                  
                  const SizedBox(height: 16),
                  
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: List.generate(
                      _availableColors.length,
                      (index) => _buildColorOption(
                        _availableColors[index],
                        index == _selectedColorIndex,
                        index,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 32),

                  // Description
                  Text(
                    "Description",
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.getTextColor(context),
                    ),
                  ).animate(delay: 600.ms).fadeIn(),
                  
                  const SizedBox(height: 12),
                  
                  Text(
                    "Experience the future of technology with ${widget.product.title}. "
                    "Designed with cutting-edge materials and powered by quantum processors, "
                    "this device redefines performance and style. Perfect for professionals "
                    "and enthusiasts who demand the best.\n\n"
                    "Key Features:\n"
                    "• Premium build quality with aerospace-grade materials\n"
                    "• Advanced cooling system for optimal performance\n"
                    "• Energy-efficient with extended battery life\n"
                    "• Compatible with all modern accessories",
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      height: 1.7,
                      color: AppConstants.getSecondaryTextColor(context),
                    ),
                  ).animate(delay: 700.ms).fadeIn(duration: 800.ms),
                  
                  const SizedBox(height: 40),

                  // You May Also Like
                  Text(
                    "You May Also Like",
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.getTextColor(context),
                    ),
                  ).animate(delay: 800.ms).fadeIn().slideX(begin: -0.2, end: 0),
                  
                  const SizedBox(height: 16),
                  
                  RecommendedHorizontalList(currentProductId: widget.product.id),
                  
                  const SizedBox(height: 120),
                ],
              ),
            ),
          ),
        ],
      ),

      // Floating Add to Cart Button
      floatingActionButton: Container(
        width: screenWidth - 32,
        height: 60,
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          gradient: AppConstants.primaryGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppConstants.primaryViolet.withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _addToCart,
            borderRadius: BorderRadius.circular(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.shopping_cart,
                  color: Colors.white,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  "Add to Cart",
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      )
          .animate()
          .slideY(begin: 1, end: 0, duration: 600.ms, curve: Curves.easeOutCubic)
          .then(delay: 100.ms)
          .shimmer(duration: 2000.ms),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildColorOption(Color color, bool isSelected, int index) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedColorIndex = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected
                ? AppConstants.primaryViolet
                : Colors.transparent,
            width: 2.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppConstants.primaryViolet.withOpacity(0.3),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.5),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
          ),
          child: isSelected
              ? const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 24,
                )
              : null,
        ),
      ),
    )
        .animate(delay: Duration(milliseconds: 500 + (index * 50)))
        .scale(duration: 400.ms, curve: Curves.easeOutBack);
  }
}