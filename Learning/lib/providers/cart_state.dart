
// lib/providers/cart_state.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:onfinty_store/models/cart_item.dart';
import 'package:onfinty_store/models/product.dart';
import 'package:onfinty_store/services/hive_service.dart';

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]) {
    _loadCart();
  }

  void _loadCart() {
    state = HiveService.loadCart();
  }

  Future<void> _saveCart() async {
    await HiveService.saveCart(state);
  }

  void addItem(Product product) {
    final existingIndex = state.indexWhere((item) => item.product.id == product.id);
    
    if (existingIndex >= 0) {
      state = [
        for (int i = 0; i < state.length; i++)
          if (i == existingIndex)
            state[i].copyWith(quantity: state[i].quantity + 1)
          else
            state[i],
      ];
    } else {
      state = [...state, CartItem(product: product, quantity: 1)];
    }
    _saveCart();
  }

  void updateQuantity(String productId, int newQuantity) {
    if (newQuantity <= 0) {
      removeItem(productId);
      return;
    }

    state = [
      for (final item in state)
        if (item.product.id == productId)
          item.copyWith(quantity: newQuantity)
        else
          item,
    ];
    _saveCart();
  }

  void increaseQuantity(String productId) {
    state = [
      for (final item in state)
        if (item.product.id == productId)
          item.copyWith(quantity: item.quantity + 1)
        else
          item,
    ];
    _saveCart();
  }

  void decreaseQuantity(String productId) {
    state = [
      for (final item in state)
        if (item.product.id == productId)
          item.quantity > 1
              ? item.copyWith(quantity: item.quantity - 1)
              : item
        else
          item,
    ];
    _saveCart();
  }

  void removeItem(String productId) {
    state = state.where((item) => item.product.id != productId).toList();
    _saveCart();
  }

  void clearCart() {
    state = [];
    _saveCart();
  }

  int get itemCount => state.fold(0, (sum, item) => sum + item.quantity);
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

final subtotalProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0.0, (sum, item) => sum + item.totalPrice);
});

final deliveryFeeProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.isEmpty ? 0.0 : 15.99;
});

// Coupon provider
final appliedCouponProvider = StateProvider<String?>((ref) => null);

final discountProvider = Provider<double>((ref) {
  final subtotal = ref.watch(subtotalProvider);
  final couponCode = ref.watch(appliedCouponProvider);
  
  if (couponCode == null) return 0.0;
  
  final coupon = HiveService.getCoupon(couponCode);
  if (coupon.isEmpty || coupon['used'] == true) return 0.0;
  
  final discount = coupon['discount'] ?? 0;
  return subtotal * (discount / 100);
});

final totalProvider = Provider<double>((ref) {
  final subtotal = ref.watch(subtotalProvider);
  final deliveryFee = ref.watch(deliveryFeeProvider);
  final discount = ref.watch(discountProvider);
  return subtotal + deliveryFee - discount;
});

final itemCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0, (sum, item) => sum + item.quantity);
});