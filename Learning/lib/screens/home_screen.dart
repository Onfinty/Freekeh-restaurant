// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:onfinty_store/constants/app_constants.dart';
import 'package:onfinty_store/models/product.dart';
import 'package:onfinty_store/providers/cart_state.dart';
import 'package:onfinty_store/services/hive_service.dart';
import 'package:onfinty_store/widgets/banner_slider.dart';
import 'package:onfinty_store/widgets/coupon_card.dart';
import 'package:onfinty_store/widgets/product_card.dart';
import 'package:onfinty_store/widgets/root_scaffold.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(navigationIndexProvider.notifier).state = 0;
    });

    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final itemCount = ref.watch(itemCountProvider);
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Scaffold(
      backgroundColor: AppConstants.darkBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'OnFiNtY',
          style: GoogleFonts.orbitron(
            fontSize: isTablet ? 32 : 28,
            fontWeight: FontWeight.bold,
            foreground: Paint()
              ..shader = AppConstants.accentGradient.createShader(
                const Rect.fromLTWH(0, 0, 200, 70),
              ),
          ),
        ).animate().shimmer(duration: 2.seconds),
        centerTitle: true,
        actions: [
          Stack(
            children: [
              IconButton(
                icon: Icon(
                  Icons.shopping_cart_outlined,
                  color: const Color.fromARGB(255, 255, 255, 255),
                ),
                onPressed: () => context.push('/cart'),
              ),
              if (itemCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Text(
                      AppConstants.formatNumber(itemCount),
                      style: GoogleFonts.robotoMono(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ).animate().scale(duration: 300.ms, curve: Curves.elasticOut),
                ),
            ],
          ),
          IconButton(
            icon: Icon(Icons.settings, color: Colors.white),
            onPressed: () {
              context.push('/settings');
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: AppConstants.responsiveSpacing(
              context,
              AppConstants.spacing16,
            ),
            right: AppConstants.responsiveSpacing(
              context,
              AppConstants.spacing16,
            ),
            top: AppConstants.spacing16,
            bottom: AppConstants.bottomNavHeight + AppConstants.spacing20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Bar
              GestureDetector(
                onTap: () => context.push('/search'),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppConstants.spacing20,
                    vertical: AppConstants.spacing16,
                  ),
                  decoration: AppConstants.cardDecoration(
                    context,
                    borderRadius: AppConstants.radiusSmall,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search, color: AppConstants.textSecondary),
                      SizedBox(width: AppConstants.spacing12),
                      Text(
                        "Search in OnFiNtY...",
                        style: AppConstants.bodyMedium(
                          context,
                        ).copyWith(color: AppConstants.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: AppConstants.spacing24),

              // Banner Slider
              const BannerSlider(),
              SizedBox(height: AppConstants.spacing32),

              // Available Coupons - Reactive with ValueListenableBuilder
              ValueListenableBuilder(
                valueListenable: Hive.box(HiveService.couponBox).listenable(),
                builder: (context, Box box, widget) {
                  final availableCoupons = HiveService.getAvailableCoupons();

                  if (availableCoupons.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            "Special Offers",
                            style: AppConstants.titleLarge(
                              context,
                            ).copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          Text("🎉", style: TextStyle(fontSize: 24)),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppConstants.primaryViolet.withOpacity(
                                0.2,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppConstants.primaryViolet.withOpacity(
                                  0.3,
                                ),
                              ),
                            ),
                            child: Text(
                              '${availableCoupons.length} Available',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppConstants.primaryViolet,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: AppConstants.spacing16),
                      SizedBox(
                        height: 150,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: availableCoupons.length,
                          itemBuilder: (context, index) {
                            final code = availableCoupons[index];
                            final coupon = HiveService.getCoupon(code);
                            return CouponCard(
                              code: code,
                              discount: coupon['discount'] ?? 0,
                              onTap: () {
                                Clipboard.setData(ClipboardData(text: code));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Row(
                                      children: [
                                        Icon(
                                          Icons.check_circle,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            'Coupon "$code" copied to clipboard!',
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    backgroundColor: AppConstants.primaryViolet,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                      SizedBox(height: AppConstants.spacing32),
                    ],
                  );
                },
              ),

              // Trending Products
              Text(
                "Trending Now 🔥",
                style: AppConstants.titleLarge(
                  context,
                ).copyWith(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: AppConstants.spacing16),
              StaggeredGrid.count(
                crossAxisCount: AppConstants.getGridCrossAxisCount(context),
                mainAxisSpacing: AppConstants.spacing16,
                crossAxisSpacing: AppConstants.spacing16,
                children: mockProducts
                    .map(
                      (p) => StaggeredGridTile.fit(
                        crossAxisCellCount: p.id == "1" || p.id == "4" ? 2 : 1,
                        child: ProductCard(
                          product: p,
                          isLoading: _isLoading,
                          onTap: () {
                            context.push('/product/${p.id}', extra: p);
                          },
                        ),
                      ),
                    )
                    .toList(),
              ),
              SizedBox(height: AppConstants.spacing32),

              // Recommended
              Text(
                "Recommended For You",
                style: AppConstants.titleLarge(
                  context,
                ).copyWith(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: AppConstants.spacing16),
              ...mockProducts.reversed
                  .take(3)
                  .map(
                    (p) => Padding(
                      padding: EdgeInsets.only(bottom: AppConstants.spacing16),
                      child: ProductCard(
                        product: p,
                        isLoading: _isLoading,
                        onTap: () {
                          context.push('/product/${p.id}', extra: p);
                        },
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
