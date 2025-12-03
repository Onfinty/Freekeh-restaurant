// lib/router/app_router.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freekeh/models/product.dart';
import 'package:freekeh/providers/cart_provider.dart';
import 'package:freekeh/screens/cart_screen.dart';
import 'package:freekeh/screens/checkout_screen.dart';
import 'package:freekeh/screens/favorites_screen.dart';
import 'package:freekeh/screens/home_screen.dart';
import 'package:freekeh/screens/order_success_screen.dart';
import 'package:freekeh/screens/orders_screen.dart';
import 'package:freekeh/screens/product_details_screen.dart';
import 'package:freekeh/screens/settings_screen.dart';
import 'package:freekeh/screens/splash_screen.dart';
import 'package:go_router/go_router.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      // Splash Screen
      GoRoute(
        path: '/',
        name: "splash",
        builder: (context, state) => const SplashScreen(),
      ),

      // Home Screen
      GoRoute(
        path: '/home',
        name: "home",
        pageBuilder: (context, state) {
          return CustomTransitionPage<void>(
            key: state.pageKey,
            child: const HomeScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
          );
        },
      ),

      // Product Details
      GoRoute(
        path: '/product-details',
        name: "product-details",
        pageBuilder: (context, state) {
          final product = state.extra as Product;
          return CustomTransitionPage<void>(
            key: state.pageKey,
            child: ProductDetailsScreen(product: product),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1, 0),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeInOut,
                )),
                child: child,
              );
            },
          );
        },
      ),

      // Cart
      GoRoute(
        path: '/cart',
        name: "cart",
        pageBuilder: (context, state) {
          return CustomTransitionPage<void>(
            key: state.pageKey,
            child: const CartScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOut,
                )),
                child: child,
              );
            },
          );
        },
      ),

      // Checkout
      GoRoute(
        path: '/checkout',
        name: "checkout",
        pageBuilder: (context, state) {
          return CustomTransitionPage<void>(
            key: state.pageKey,
            child: const CheckoutScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(1, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
          );
        },
      ),

      // Order Success
      GoRoute(
        path: '/order-success',
        name: "order-success",
        pageBuilder: (context, state) {
          final order = state.extra as Order;
          return CustomTransitionPage<void>(
            key: state.pageKey,
            child: OrderSuccessScreen(order: order),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return ScaleTransition(
                scale: Tween<double>(begin: 0.8, end: 1.0).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOut,
                  ),
                ),
                child: FadeTransition(
                  opacity: animation,
                  child: child,
                ),
              );
            },
          );
        },
      ),

      // Orders History
      GoRoute(
        path: '/orders',
        name: "orders",
        pageBuilder: (context, state) {
          return CustomTransitionPage<void>(
            key: state.pageKey,
            child: const OrdersScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
          );
        },
      ),

      // Favorites
      GoRoute(
        path: '/favorites',
        name: "favorites",
        pageBuilder: (context, state) {
          return CustomTransitionPage<void>(
            key: state.pageKey,
            child: const FavoritesScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
          );
        },
      ),

      // Settings
      GoRoute(
        
        path: '/settings',
        name: "settings",
        pageBuilder: (context, state) {
          return CustomTransitionPage<void>(
            key: state.pageKey,
            child: const SettingsScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1, 0),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeInOut,
                )),
                child: child,
              );
            },
          );
        },
      ),
    ],
  );
});