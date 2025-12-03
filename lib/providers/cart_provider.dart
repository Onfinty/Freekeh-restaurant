// lib/providers/cart_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freekeh/models/product.dart';
import 'package:freekeh/services/hive_service.dart';

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]) {
    _loadCart();
  }

  // تحميل السلة من Hive
  void _loadCart() {
    final savedCart = HiveService.loadCart();
    state = savedCart;
  }

  // حفظ السلة في Hive
  Future<void> _saveCart() async {
    await HiveService.saveCart(state);
  }

  // إضافة منتج للسلة
  void addToCart(CartItem item) {
    final existingIndex = state.indexWhere((cartItem) =>
        cartItem.product.id == item.product.id &&
        _addonsEqual(cartItem.selectedAddons, item.selectedAddons));

    if (existingIndex >= 0) {
      state = [
        ...state.sublist(0, existingIndex),
        state[existingIndex].copyWith(
          quantity: state[existingIndex].quantity + item.quantity,
        ),
        ...state.sublist(existingIndex + 1),
      ];
    } else {
      state = [...state, item];
    }
    _saveCart();
  }

  // تحديث كمية المنتج
  void updateQuantity(int index, int newQuantity) {
    if (newQuantity <= 0) {
      removeFromCart(index);
      return;
    }

    state = [
      ...state.sublist(0, index),
      state[index].copyWith(quantity: newQuantity),
      ...state.sublist(index + 1),
    ];
    _saveCart();
  }

  // حذف منتج من السلة
  void removeFromCart(int index) {
    state = [...state.sublist(0, index), ...state.sublist(index + 1)];
    _saveCart();
  }

  // تفريغ السلة
  void clearCart() {
    state = [];
    _saveCart();
  }

  // المجموع الكلي
  double get totalPrice {
    return state.fold(0, (sum, item) => sum + item.totalPrice);
  }

  // عدد العناصر
  int get itemCount {
    return state.fold(0, (sum, item) => sum + item.quantity);
  }

  // مقارنة الإضافات
  bool _addonsEqual(List<ProductAddon> addons1, List<ProductAddon> addons2) {
    if (addons1.length != addons2.length) return false;
    final ids1 = addons1.map((a) => a.id).toSet();
    final ids2 = addons2.map((a) => a.id).toSet();
    return ids1.containsAll(ids2) && ids2.containsAll(ids1);
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

final cartItemCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0, (sum, item) => sum + item.quantity);
});

final cartTotalProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0, (sum, item) => sum + item.totalPrice);
});

// Provider للمنتجات المفضلة مع Hive
class FavoritesNotifier extends StateNotifier<Set<String>> {
  FavoritesNotifier() : super({}) {
    _loadFavorites();
  }

  void _loadFavorites() {
    final savedFavorites = HiveService.loadFavorites();
    state = savedFavorites;
  }

  Future<void> _saveFavorites() async {
    await HiveService.saveFavorites(state);
  }

  void toggleFavorite(String productId) {
    if (state.contains(productId)) {
      state = {...state}..remove(productId);
    } else {
      state = {...state, productId};
    }
    _saveFavorites();
  }

  bool isFavorite(String productId) {
    return state.contains(productId);
  }
}

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, Set<String>>((ref) {
  return FavoritesNotifier();
});

// Provider لحالة الطلب
enum OrderStatus {
  pending,
  confirmed,
  preparing,
  ready,
  delivered,
}

class Order {
  final String id;
  final List<CartItem> items;
  final double total;
  final DateTime orderTime;
  final OrderStatus status;
  final String? deliveryAddress;
  final String? phoneNumber;
  final String? notes;

  Order({
    required this.id,
    required this.items,
    required this.total,
    required this.orderTime,
    this.status = OrderStatus.pending,
    this.deliveryAddress,
    this.phoneNumber,
    this.notes,
  });

  Order copyWith({
    String? id,
    List<CartItem>? items,
    double? total,
    DateTime? orderTime,
    OrderStatus? status,
    String? deliveryAddress,
    String? phoneNumber,
    String? notes,
  }) {
    return Order(
      id: id ?? this.id,
      items: items ?? this.items,
      total: total ?? this.total,
      orderTime: orderTime ?? this.orderTime,
      status: status ?? this.status,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      notes: notes ?? this.notes,
    );
  }
}

class OrdersNotifier extends StateNotifier<List<Order>> {
  OrdersNotifier() : super([]) {
    _loadOrders();
  }

  void _loadOrders() {
    final savedOrders = HiveService.loadOrders();
    state = savedOrders;
  }

  Future<void> _saveOrders() async {
    await HiveService.saveOrders(state);
  }

  void addOrder(Order order) {
    state = [order, ...state];
    _saveOrders();
  }

  void updateOrderStatus(String orderId, OrderStatus newStatus) {
    state = state.map((order) {
      if (order.id == orderId) {
        return order.copyWith(status: newStatus);
      }
      return order;
    }).toList();
    _saveOrders();
  }

  // حذف طلب
  void deleteOrder(String orderId) {
    state = state.where((order) => order.id != orderId).toList();
    _saveOrders();
  }

  // مسح جميع الطلبات
  void clearOrders() {
    state = [];
    _saveOrders();
  }
}

final ordersProvider = StateNotifierProvider<OrdersNotifier, List<Order>>((ref) {
  return OrdersNotifier();
});