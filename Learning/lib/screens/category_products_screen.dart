// lib/screens/category_products_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onfinty_store/constants/app_constants.dart';
import 'package:onfinty_store/models/category.dart';
import 'package:onfinty_store/models/product.dart';
import 'package:onfinty_store/widgets/product_card.dart';
import 'package:onfinty_store/widgets/sorting_chip.dart';
import 'package:skeletonizer/skeletonizer.dart';

class CategoryProductsScreen extends StatefulWidget {
  final Category category;

  const CategoryProductsScreen({super.key, required this.category});

  @override
  State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  String _sortBy = "newest";
  bool _isLoading = true;

  List<Product> get _filteredProducts {
    final categoryMap = {
      "electronics": [
        "1",
        "5",
        "6",
        "7",
        "8",
        "9",
        "11",
        "12",
        "13",
        "14",
        "15",
        "16",
      ],
      "fashion": ["2"],
      "gaming": ["5"],
      "arvr": ["4"],
      "audio": ["1"],
      "wearables": ["3"],
      "home": ["6"],
      "accessories": ["2", "3"],
    };

    var products = mockProducts.where((p) {
      return categoryMap[widget.category.id]?.contains(p.id) ?? false;
    }).toList();

    // Apply sorting
    switch (_sortBy) {
      case "price_low":
        products.sort((a, b) => a.price.compareTo(b.price));
        break;
      case "price_high":
        products.sort((a, b) => b.price.compareTo(a.price));
        break;
      case "rating":
        products.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case "newest":
      default:
        products.sort((a, b) => (b.isNew ? 1 : 0).compareTo(a.isNew ? 1 : 0));
        break;
    }

    return products;
  }

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final products = _filteredProducts;

    return Scaffold(
      backgroundColor: AppConstants.darkBg,
      appBar: AppBar(
        title: Text(
          widget.category.name,
          style: GoogleFonts.orbitron(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list, color: Colors.white),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    "Use sorting chips below!",
                    style: AppConstants.bodyMedium(context),
                  ),
                  backgroundColor: AppConstants.primaryViolet,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: AppConstants.darkBg,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  SortingChip(
                    label: "Newest",
                    isSelected: _sortBy == "newest",
                    onTap: () => setState(() => _sortBy = "newest"),
                  ),
                  const SizedBox(width: 12),
                  SortingChip(
                    label: "Price: Low to High",
                    isSelected: _sortBy == "price_low",
                    onTap: () => setState(() => _sortBy = "price_low"),
                  ),
                  const SizedBox(width: 12),
                  SortingChip(
                    label: "Price: High to Low",
                    isSelected: _sortBy == "price_high",
                    onTap: () => setState(() => _sortBy = "price_high"),
                  ),
                  const SizedBox(width: 12),
                  SortingChip(
                    label: "Top Rated",
                    isSelected: _sortBy == "rating",
                    onTap: () => setState(() => _sortBy = "rating"),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Skeletonizer(
              enabled: _isLoading,
              child: products.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 80,
                            color: AppConstants.textSecondary,
                          ),
                          SizedBox(height: AppConstants.spacing16),
                          Text(
                            'No products in this category',
                            style: AppConstants.headlineMedium(context),
                          ),
                        ],
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(16),
                      child: MasonryGridView.count(
                        crossAxisCount: MediaQuery.of(context).size.width > 600
                            ? 3
                            : 2,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return ProductCard(
                            product: product,
                            isLoading: _isLoading,
                            onTap: () {
                              context.push(
                                '/product/${product.id}',
                                extra: product,
                              );
                            },
                          );
                        },
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
