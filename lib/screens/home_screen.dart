// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freekeh/core/app_theme.dart';
import 'package:freekeh/models/product.dart';
import 'package:freekeh/providers/cart_provider.dart';
import 'package:freekeh/widgets/banner_slider.dart';
import 'package:freekeh/widgets/product_card.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String selectedCategory = 'الكل';
  final List<String> categories = [
    'الكل',
    'وجبات رئيسية',
    'وجبات خفيفة',
    'مقبلات',
  ];

  List<Product> get filteredProducts {
    if (selectedCategory == 'الكل') {
      return mockProducts;
    }
    return mockProducts.where((p) => p.category == selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    final cartItemCount = ref.watch(cartItemCountProvider);

    return Scaffold(
      backgroundColor: AppTheme.primary,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryLight,
        title: Text(
          "فريـــــــكـة",
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: 30,
            fontWeight: FontWeight.bold,
            foreground: Paint()
              ..shader = LinearGradient(
                colors: [
                  AppTheme.primary,
                  const Color.fromARGB(255, 17, 37, 28),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ).createShader(const Rect.fromLTWH(0, 0, 200, 70)),
          ),
        ).animate().shimmer(duration: 2.seconds),
        centerTitle: false,
        elevation: 7,
        shadowColor: Colors.black,
        actions: [
          // زر السلة
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined, size: 28),
                color: AppTheme.primary,
                onPressed: () {
                  context.push('/cart');
                },
              ),
              if (cartItemCount > 0)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 20,
                      minHeight: 20,
                    ),
                    child: Text(
                      '$cartItemCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ).animate().scale(),
                ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: _buildDrawer(context),
      body: CustomScrollView(
        slivers: [
          // البانر
          SliverToBoxAdapter(
            child: Column(
              children: [
                const SizedBox(height: 20),
                const BannerSlider(),
                const SizedBox(height: 20),
              ],
            ),
          ),

          // الفئات
          SliverToBoxAdapter(
            child: SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final isSelected = selectedCategory == category;
                  return Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedCategory = category;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: isSelected
                                ? Colors.white
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Text(
                          category,
                          style: TextStyle(
                            fontFamily: 'ReemKufi',
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? AppTheme.primary : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ).animate().fadeIn(delay: 200.ms),
          ),

          // العنوان
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 20, 26, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "الأكثر طلباً",
                    style: TextStyle(
                      fontFamily: 'ReemKufi',
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryLight,
                    ),
                  ),
                  Text(
                    '${filteredProducts.length} منتج',
                    style: TextStyle(
                      fontFamily: 'ReemKufi',
                      fontSize: 16,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 300.ms),
            ),
          ),

          // قائمة المنتجات
          filteredProducts.isEmpty
              ? SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.restaurant_menu,
                          size: 80,
                          color: Colors.white.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'لا توجد منتجات في هذه الفئة',
                          style: TextStyle(
                            fontFamily: 'ReemKufi',
                            fontSize: 18,
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 19,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.6,
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      return ProductCard(product: filteredProducts[index]);
                    }, childCount: filteredProducts.length),
                  ),
                ),
        ],
      ),
      floatingActionButton: cartItemCount > 0
          ? FloatingActionButton.extended(
              onPressed: () {
                context.push('/cart');
              },
              backgroundColor: Colors.white,
              icon: const Icon(Icons.shopping_cart, color: AppTheme.primary),
              label: Text(
                'عرض السلة ($cartItemCount)',
                style: const TextStyle(
                  fontFamily: 'ReemKufi',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primary,
                ),
              ),
            ).animate().fadeIn().slideY(begin: 0.5)
          : null,
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Container(
        color: AppTheme.primaryLight,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primary, AppTheme.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 12),
                  const Text(
                    'فريــــكة',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 38,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Text(
                    'أصل الأكل السوري',
                    style: TextStyle(
                      fontSize: 17,
                      color: Colors.white,
                      fontFamily: 'ReemKufi',
                    ),
                  ),
                ],
              ),
            ),
            _buildDrawerItem(
              icon: Icons.home,
              title: 'الرئيسية',
              onTap: () {
                context.pop();
              },
            ),
            _buildDrawerItem(
              icon: Icons.shopping_cart,
              title: 'السلة',
              onTap: () {
                context.pop();
                context.push('/cart');
              },
            ),
            _buildDrawerItem(
              icon: Icons.receipt_long,
              title: 'طلباتي',
              onTap: () {
                context.pop();
                context.push('/orders');
              },
            ),
            _buildDrawerItem(
              icon: Icons.favorite,
              title: 'المفضلة',
              onTap: () {
                context.pop();
                context.push('/favorites');
              },

            ),
            _buildDrawerItem(
              icon: Icons.settings,
              title: 'الاعدادات',
              onTap: () {
                context.pop();
                context.push('/settings');
              },
            ),

            const Divider(),
            _buildDrawerItem(
              icon: Icons.info_outline,
              title: 'عن المطور',
              onTap: () {
                context.pop();
                _showAboutDialog(context);
              },
            ),
            _buildDrawerItem(
              icon: Icons.phone,
              title: 'اتصل بنا',
              onTap: () {
                context.pop();
                _showContactDialog(context);
              },

            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primary),
      title: Text(
        title,
        style: const TextStyle(
          fontFamily: 'ReemKufi',
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppTheme.onPrimaryContainer,
        ),
      ),
      onTap: onTap,
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'عن المطور',
          style: TextStyle(fontFamily: 'ReemKufi'),
          textAlign: TextAlign.center,
        ),
        content: const Text(
          'المطور هو كيرلس سامح العالمي الفشيخ الي مفيش زيه اتنين',
          textAlign: TextAlign.center,
          style: TextStyle(height: 1.5),
        ),
        actions: [
          Center(
            child: TextButton(
              onPressed: () => context.pop(),
              child: const Text(
                'حسناً',
                style: TextStyle(fontFamily: 'ReemKufi', fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showContactDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'اتصل بنا',
          style: TextStyle(fontFamily: 'ReemKufi'),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildContactInfo(Icons.phone, 'الهاتف', '01234567890'),
            const SizedBox(height: 12),
            _buildContactInfo(Icons.location_on, 'العنوان', 'المنيا، مصر'),
            const SizedBox(height: 12),
            _buildContactInfo(Icons.access_time, 'أوقات العمل', '9 ص - 11 م'),
          ],
        ),
        actions: [
          Center(
            child: TextButton(
              onPressed: () => context.pop(),
              child: const Text(
                'حسناً',
                style: TextStyle(fontFamily: 'ReemKufi', fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactInfo(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primary, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontFamily: 'ReemKufi',
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
