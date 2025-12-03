// lib/router/app_router.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:onfinty_store/models/category.dart';
import 'package:onfinty_store/models/product.dart';
import 'package:onfinty_store/screens/addresses_screen.dart';
import 'package:onfinty_store/screens/cart_screen.dart';
import 'package:onfinty_store/screens/categories_screen.dart';
import 'package:onfinty_store/screens/category_products_screen.dart';
import 'package:onfinty_store/screens/favorites_screen.dart';
import 'package:onfinty_store/screens/home_screen.dart';
import 'package:onfinty_store/screens/orders_screen.dart';
import 'package:onfinty_store/screens/product_details_screen.dart';
import 'package:onfinty_store/screens/profile_screen.dart';
import 'package:onfinty_store/screens/search_screen.dart';
import 'package:onfinty_store/screens/settings_screen.dart';
import 'package:onfinty_store/screens/splash_screen.dart';
import 'package:onfinty_store/screens/support_screen.dart';
import 'package:onfinty_store/widgets/root_scaffold.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      // Splash - No bottom nav
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // Shell route for screens WITH bottom navigation
      ShellRoute(
        builder: (context, state, child) {
          return RootScaffold(child: child);
        },
        routes: [
          GoRoute(
            path: '/home',
            name: 'home',
            pageBuilder: (context, state) => _buildPageWithTransition(
              context,
              state,
              const HomeScreen(),
            ),
          ),
          GoRoute(
            path: '/categories',
            name: 'categories',
            pageBuilder: (context, state) => _buildPageWithTransition(
              context,
              state,
              const CategoriesScreen(),
            ),
          ),
          GoRoute(
            path: '/cart',
            name: 'cart',
            pageBuilder: (context, state) => _buildPageWithTransition(
              context,
              state,
              const CartScreen(),
            ),
          ),
          GoRoute(
            path: '/profile',
            name: 'profile',
            pageBuilder: (context, state) => _buildPageWithTransition(
              context,
              state,
              const ProfileScreen(),
            ),
          ),
        ],
      ),

      // Screens WITHOUT bottom navigation
      GoRoute(
        path: '/search',
        name: 'search',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context,
          state,
          const SearchScreen(),
        ),
      ),
      GoRoute(
        path: '/product/:id',
        name: 'product_details',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context,
          state,
          ProductDetailsScreen(product: state.extra! as Product),
        ),
      ),
      GoRoute(
        path: '/category/:id',
        name: 'category_products',
        pageBuilder: (context, state) {
          final category = state.extra as Category;
          return _buildPageWithTransition(
            context,
            state,
            CategoryProductsScreen(category: category),
          );
        },
      ),
      GoRoute(
        path: '/orders',
        name: 'orders',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context,
          state,
          const OrdersScreen(),
        ),
      ),
      GoRoute(
        path: '/favorites',
        name: 'favorites',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context,
          state,
          const FavoritesScreen(),
        ),
      ),
      GoRoute(
        path: '/addresses',
        name: 'addresses',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context,
          state,
          const AddressesScreen(),
        ),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context,
          state,
          const SettingsScreen(),
        ),
      ),
      GoRoute(
        path: '/support',
        name: 'support',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context,
          state,
          const SupportScreen(),
        ),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.uri}'),
      ),
    ),
  );
});

// Smooth page transitions
Page<dynamic> _buildPageWithTransition(
  BuildContext context,
  GoRouterState state,
  Widget child,
) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
        child: child,
      );
    },
  );
}