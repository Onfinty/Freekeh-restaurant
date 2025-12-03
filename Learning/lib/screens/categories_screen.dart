// lib/screens/categories_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onfinty_store/constants/app_constants.dart';
import 'package:onfinty_store/models/category.dart';
import 'package:onfinty_store/widgets/category_card.dart';
import 'package:onfinty_store/widgets/root_scaffold.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Set navigation index
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(navigationIndexProvider.notifier).state = 1;
    });
    
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = AppConstants.getGridCrossAxisCount(context);

    return Scaffold(
      backgroundColor: AppConstants.darkBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Categories',
          style: GoogleFonts.orbitron(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            foreground: Paint()
              ..shader = AppConstants.accentGradient
                  .createShader(const Rect.fromLTWH(0, 0, 200, 70)),
          ),
        ).animate().shimmer(duration: 2.seconds),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: AppConstants.responsiveSpacing(context, AppConstants.spacing20),
            right: AppConstants.responsiveSpacing(context, AppConstants.spacing20),
            top: AppConstants.spacing20,
            
          ),
          child: GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              childAspectRatio: 1.2,
              crossAxisSpacing: AppConstants.spacing20,
              mainAxisSpacing: AppConstants.spacing20,
            ),
            itemCount: mockCategories.length,
            itemBuilder: (context, index) {
              final category = mockCategories[index];
              return CategoryCard(
                category: category,
                isLoading: _isLoading,
                onTap: () {
                  context.push('/category/${category.id}', extra: category);
                },
              );
            },
          ),
        ),
      ),
    );
  }
}