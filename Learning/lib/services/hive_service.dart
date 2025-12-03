// lib/services/hive_service.dart
import 'package:hive_flutter/hive_flutter.dart';
import 'package:onfinty_store/models/cart_item.dart';
import 'package:onfinty_store/models/product.dart';

class HiveService {
  static const String cartBox = 'cart';
  static const String favoritesBox = 'favorites';
  static const String recentSearchesBox = 'recentSearches';
  static const String settingsBox = 'settings';
  static const String userBox = 'user';
  static const String couponBox = 'coupons';

  // Initialize Hive
  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Open all boxes
    await Hive.openBox(cartBox);
    await Hive.openBox(favoritesBox);
    await Hive.openBox(recentSearchesBox);
    await Hive.openBox(settingsBox);
    await Hive.openBox(userBox);
    await Hive.openBox(couponBox);
    
    // Initialize default coupons if not exist
    await _initDefaultCoupons();
  }

  static Future<void> _initDefaultCoupons() async {
    final box = Hive.box(couponBox);
    final defaultCoupons = {
        'ONFINTY': {'discount': 77, 'used': false},
        'SUPER50': {'discount': 50, 'used': false},
        'FIRST15': {'discount': 15, 'used': false},
      };
      
      for (var entry in defaultCoupons.entries) {
        await box.put(entry.key, entry.value);
      }
      
      return ;
  }

  // Cart Operations
  static Future<void> saveCart(List<CartItem> items) async {
    final box = Hive.box(cartBox);
    final cartData = items.map((item) => {
      'productId': item.product.id,
      'title': item.product.title,
      'price': item.product.price,
      'imageUrl': item.product.imageUrl,
      'rating': item.product.rating,
      'isNew': item.product.isNew,
      'quantity': item.quantity,
    }).toList();
    await box.put('items', cartData);
  }

  static List<CartItem> loadCart() {
    final box = Hive.box(cartBox);
    final cartData = box.get('items', defaultValue: []) as List;
    
    return cartData.map((item) {
      final product = Product(
        id: item['productId'],
        title: item['title'],
        price: item['price'],
        imageUrl: item['imageUrl'],
        rating: item['rating'] ?? 4.5,
        isNew: item['isNew'] ?? false,
      );
      return CartItem(product: product, quantity: item['quantity']);
    }).toList();
  }

  // Favorites Operations
  static Future<void> saveFavorites(List<Product> products) async {
    final box = Hive.box(favoritesBox);
    final favData = products.map((p) => {
      'id': p.id,
      'title': p.title,
      'price': p.price,
      'imageUrl': p.imageUrl,
      'rating': p.rating,
      'isNew': p.isNew,
    }).toList();
    await box.put('items', favData);
  }

  static List<Product> loadFavorites() {
    final box = Hive.box(favoritesBox);
    final favData = box.get('items', defaultValue: []) as List;
    
    return favData.map((item) => Product(
      id: item['id'],
      title: item['title'],
      price: item['price'],
      imageUrl: item['imageUrl'],
      rating: item['rating'] ?? 4.5,
      isNew: item['isNew'] ?? false,
    )).toList();
  }

  // Recent Searches
  static Future<void> saveRecentSearches(List<String> searches) async {
    final box = Hive.box(recentSearchesBox);
    await box.put('searches', searches);
  }

  static List<String> loadRecentSearches() {
    final box = Hive.box(recentSearchesBox);
    final searches = box.get('searches', defaultValue: []) as List;
    return searches.cast<String>();
  }

  // Settings
  static Future<void> saveSetting(String key, dynamic value) async {
    final box = Hive.box(settingsBox);
    await box.put(key, value);
  }

  static dynamic loadSetting(String key, {dynamic defaultValue}) {
    final box = Hive.box(settingsBox);
    return box.get(key, defaultValue: defaultValue);
  }

  // User Data
  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    final box = Hive.box(userBox);
    await box.put('user', userData);
  }

  static Map<String, dynamic>? loadUserData() {
    final box = Hive.box(userBox);
    final data = box.get('user');
    return data != null ? Map<String, dynamic>.from(data) : null;
  }

  // Coupon Operations
  static Map<String, dynamic> getCoupon(String code) {
    final box = Hive.box(couponBox);
    final coupon = box.get(code);
    return coupon != null ? Map<String, dynamic>.from(coupon) : {};
  }

  // Add a new coupon
  static Future<bool> addCoupon(String code, int discount) async {
    try {
      final box = Hive.box(couponBox);
      
      // Check if coupon already exists
      if (box.containsKey(code)) {
        return false; // Coupon already exists
      }
      
      // IMPORTANT: Create a NEW Map instance - don't reuse existing references
      final newCoupon = <String, dynamic>{
        'discount': discount,
        'used': false,
      };
      
      await box.put(code, newCoupon);
      
      return true;
    } catch (e) {
      print('Error adding coupon: $e');
      return false;
    }
  }

  // Update an existing coupon
  static Future<bool> updateCoupon(String code, int discount) async {
    try {
      final box = Hive.box(couponBox);
      
      if (!box.containsKey(code)) {
        return false; // Coupon doesn't exist
      }
      
      // IMPORTANT: Get the existing coupon, create a NEW Map, then put it back
      final existingCoupon = box.get(code);
      final updatedCoupon = <String, dynamic>{
        'discount': discount,
        'used': existingCoupon['used'] ?? false,
      };
      
      await box.put(code, updatedCoupon);
      
      return true;
    } catch (e) {
      print('Error updating coupon: $e');
      return false;
    }
  }

  // Delete a coupon
  static Future<bool> deleteCoupon(String code) async {
    try {
      final box = Hive.box(couponBox);
      await box.delete(code);
      return true;
    } catch (e) {
      print('Error deleting coupon: $e');
      return false;
    }
  }

  // Get all coupons (including used ones)
  static Map<String, Map<String, dynamic>> getAllCoupons() {
    final box = Hive.box(couponBox);
    final Map<String, Map<String, dynamic>> coupons = {};
    
    for (var key in box.keys) {
      final coupon = box.get(key);
      if (coupon != null) {
        coupons[key.toString()] = Map<String, dynamic>.from(coupon);
      }
    }
    
    return coupons;
  }

  static Future<void> markCouponUsed(String code) async {
    final box = Hive.box(couponBox);
    final coupon = box.get(code);
    if (coupon != null) {
      // IMPORTANT: Create a NEW Map instance to trigger listener
      final updatedCoupon = <String, dynamic>{
        'discount': coupon['discount'],
        'used': true,
      };
      await box.put(code, updatedCoupon);
    }
  }

  static Future<void> resetCoupons() async {
    final box = Hive.box(couponBox);
    final allKeys = box.keys.toList();
    
    for (var key in allKeys) {
      final coupon = box.get(key);
      if (coupon != null) {
        // IMPORTANT: Create a NEW Map instance to trigger listener
        final resetCoupon = <String, dynamic>{
          'discount': coupon['discount'],
          'used': false,
        };
        await box.put(key, resetCoupon);
      }
    }
  }

  static List<String> getAvailableCoupons() {
    final box = Hive.box(couponBox);
    return box.keys
        .where((key) {
          final coupon = box.get(key);
          return coupon != null && coupon['used'] == false;
        })
        .cast<String>()
        .toList();
  }

  // Clear cache data (favorites, coupons, recent searches)
  static Future<void> clearCacheData() async {
    // Clear favorites (already handled by provider)
    await Hive.box(favoritesBox).clear();
    
    // Clear recent searches
    await Hive.box(recentSearchesBox).clear();
    
    // Reset all coupons to unused
    await resetCoupons();
  }

  // Clear all data
  static Future<void> clearAll() async {
    await Hive.box(cartBox).clear();
    await Hive.box(favoritesBox).clear();
    await Hive.box(recentSearchesBox).clear();
    await Hive.box(settingsBox).clear();
    await Hive.box(userBox).clear();
    await Hive.box(couponBox).clear();
  }
}