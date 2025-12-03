// lib/services/hive_service.dart

import 'package:hive_flutter/hive_flutter.dart';
import 'package:freekeh/models/product.dart';
import 'package:freekeh/providers/cart_provider.dart';

class HiveService {
  // أسماء الصناديق
  static const String cartBoxName = 'cart_box';
  static const String favoritesBoxName = 'favorites_box';
  static const String ordersBoxName = 'orders_box';
  static const String settingsBoxName = 'settings_box';

  // تهيئة Hive
  static Future<void> init() async {
    await Hive.initFlutter();
    
    // تسجيل المحولات
    Hive.registerAdapter(ProductAdapter());
    Hive.registerAdapter(ProductAddonAdapter());
    Hive.registerAdapter(CartItemAdapter());
    Hive.registerAdapter(AddonTypeAdapter());
    Hive.registerAdapter(OrderAdapter());
    Hive.registerAdapter(OrderStatusAdapter());
    
    // فتح الصناديق
    await Hive.openBox<Map>(cartBoxName);
    await Hive.openBox<String>(favoritesBoxName);
    await Hive.openBox<Map>(ordersBoxName);
    await Hive.openBox(settingsBoxName);
  }

  // الحصول على الصناديق
  static Box<Map> get cartBox => Hive.box<Map>(cartBoxName);
  static Box<String> get favoritesBox => Hive.box<String>(favoritesBoxName);
  static Box<Map> get ordersBox => Hive.box<Map>(ordersBoxName);
  static Box get settingsBox => Hive.box(settingsBoxName);

  // حفظ السلة
  static Future<void> saveCart(List<CartItem> items) async {
    final box = cartBox;
    await box.clear();
    for (int i = 0; i < items.length; i++) {
      await box.put(i, items[i].toMap());
    }
  }

  // تحميل السلة
  static List<CartItem> loadCart() {
    final box = cartBox;
    return box.values.map((map) => CartItemExtension.fromMap(map)).toList();
  }

  // حفظ المفضلة
  static Future<void> saveFavorites(Set<String> favorites) async {
    final box = favoritesBox;
    await box.clear();
    for (var id in favorites) {
      await box.add(id);
    }
  }

  // تحميل المفضلة
  static Set<String> loadFavorites() {
    final box = favoritesBox;
    return box.values.toSet();
  }

  // حفظ الطلبات
  static Future<void> saveOrders(List<Order> orders) async {
    final box = ordersBox;
    await box.clear();
    for (int i = 0; i < orders.length; i++) {
      await box.put(i, orders[i].toMap());
    }
  }

  // تحميل الطلبات
  static List<Order> loadOrders() {
    final box = ordersBox;
    return box.values.map((map) => OrderExtension.fromMap(map)).toList();
  }

  // حفظ آخر عنوان توصيل
  static Future<void> saveLastAddress(String address) async {
    await settingsBox.put('last_address', address);
  }

  // تحميل آخر عنوان توصيل
  static String? getLastAddress() {
    return settingsBox.get('last_address');
  }

  // حفظ آخر رقم هاتف
  static Future<void> saveLastPhone(String phone) async {
    await settingsBox.put('last_phone', phone);
  }

  // تحميل آخر رقم هاتف
  static String? getLastPhone() {
    return settingsBox.get('last_phone');
  }

  // حفظ اسم المستخدم
  static Future<void> saveUserName(String name) async {
    await settingsBox.put('user_name', name);
  }

  // تحميل اسم المستخدم
  static String? getUserName() {
    return settingsBox.get('user_name');
  }

  // حفظ طريقة الدفع المفضلة
  static Future<void> savePreferredPayment(String method) async {
    await settingsBox.put('preferred_payment', method);
  }

  // تحميل طريقة الدفع المفضلة
  static String? getPreferredPayment() {
    return settingsBox.get('preferred_payment');
  }

  // حفظ وضع الثيم (للمستقبل)
  static Future<void> saveThemeMode(bool isDark) async {
    await settingsBox.put('is_dark_mode', isDark);
  }

  // تحميل وضع الثيم
  static bool getThemeMode() {
    return settingsBox.get('is_dark_mode', defaultValue: false);
  }

  // مسح جميع البيانات
  static Future<void> clearAllData() async {
    await cartBox.clear();
    await favoritesBox.clear();
    await ordersBox.clear();
    await settingsBox.clear();
  }
}

// محولات Hive

// محول Product
class ProductAdapter extends TypeAdapter<Product> {
  @override
  final int typeId = 0;

  @override
  Product read(BinaryReader reader) {
    return Product(
      id: reader.read(),
      title: reader.read(),
      price: reader.read(),
      imageUrl: reader.read(),
      description: reader.read(),
      category: reader.read(),
      ingredients: List<String>.from(reader.read()),
      preparationTime: reader.read(),
      isPopular: reader.read(),
      rating: reader.read(),
      reviewCount: reader.read(),
    );
  }

  @override
  void write(BinaryWriter writer, Product obj) {
    writer.write(obj.id);
    writer.write(obj.title);
    writer.write(obj.price);
    writer.write(obj.imageUrl);
    writer.write(obj.description);
    writer.write(obj.category);
    writer.write(obj.ingredients);
    writer.write(obj.preparationTime);
    writer.write(obj.isPopular);
    writer.write(obj.rating);
    writer.write(obj.reviewCount);
  }
}

// محول ProductAddon
class ProductAddonAdapter extends TypeAdapter<ProductAddon> {
  @override
  final int typeId = 1;

  @override
  ProductAddon read(BinaryReader reader) {
    return ProductAddon(
      id: reader.read(),
      name: reader.read(),
      price: reader.read(),
      imageUrl: reader.read(),
      type: AddonType.values[reader.read()],
    );
  }

  @override
  void write(BinaryWriter writer, ProductAddon obj) {
    writer.write(obj.id);
    writer.write(obj.name);
    writer.write(obj.price);
    writer.write(obj.imageUrl);
    writer.write(obj.type.index);
  }
}

// محول AddonType
class AddonTypeAdapter extends TypeAdapter<AddonType> {
  @override
  final int typeId = 2;

  @override
  AddonType read(BinaryReader reader) {
    return AddonType.values[reader.read()];
  }

  @override
  void write(BinaryWriter writer, AddonType obj) {
    writer.write(obj.index);
  }
}

// محول CartItem
class CartItemAdapter extends TypeAdapter<CartItem> {
  @override
  final int typeId = 3;

  @override
  CartItem read(BinaryReader reader) {
    return CartItem(
      product: reader.read(),
      quantity: reader.read(),
      selectedAddons: List<ProductAddon>.from(reader.read()),
      specialInstructions: reader.read(),
    );
  }

  @override
  void write(BinaryWriter writer, CartItem obj) {
    writer.write(obj.product);
    writer.write(obj.quantity);
    writer.write(obj.selectedAddons);
    writer.write(obj.specialInstructions);
  }
}

// محول Order
class OrderAdapter extends TypeAdapter<Order> {
  @override
  final int typeId = 4;

  @override
  Order read(BinaryReader reader) {
    return Order(
      id: reader.read(),
      items: List<CartItem>.from(reader.read()),
      total: reader.read(),
      orderTime: DateTime.fromMillisecondsSinceEpoch(reader.read()),
      status: OrderStatus.values[reader.read()],
      deliveryAddress: reader.read(),
      phoneNumber: reader.read(),
      notes: reader.read(),
    );
  }

  @override
  void write(BinaryWriter writer, Order obj) {
    writer.write(obj.id);
    writer.write(obj.items);
    writer.write(obj.total);
    writer.write(obj.orderTime.millisecondsSinceEpoch);
    writer.write(obj.status.index);
    writer.write(obj.deliveryAddress);
    writer.write(obj.phoneNumber);
    writer.write(obj.notes);
  }
}

// محول OrderStatus
class OrderStatusAdapter extends TypeAdapter<OrderStatus> {
  @override
  final int typeId = 5;

  @override
  OrderStatus read(BinaryReader reader) {
    return OrderStatus.values[reader.read()];
  }

  @override
  void write(BinaryWriter writer, OrderStatus obj) {
    writer.write(obj.index);
  }
}

// إضافة دوال التحويل للنماذج
extension ProductExtension on Product {
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'price': price,
      'imageUrl': imageUrl,
      'description': description,
      'category': category,
      'ingredients': ingredients,
      'preparationTime': preparationTime,
      'isPopular': isPopular,
      'rating': rating,
      'reviewCount': reviewCount,
    };
  }

  static Product fromMap(Map<dynamic, dynamic> map) {
    return Product(
      id: map['id'],
      title: map['title'],
      price: map['price'],
      imageUrl: map['imageUrl'],
      description: map['description'],
      category: map['category'],
      ingredients: List<String>.from(map['ingredients']),
      preparationTime: map['preparationTime'],
      isPopular: map['isPopular'],
      rating: map['rating'],
      reviewCount: map['reviewCount'],
    );
  }
}

extension ProductAddonExtension on ProductAddon {
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'imageUrl': imageUrl,
      'type': type.index,
    };
  }

  static ProductAddon fromMap(Map<dynamic, dynamic> map) {
    return ProductAddon(
      id: map['id'],
      name: map['name'],
      price: map['price'],
      imageUrl: map['imageUrl'],
      type: AddonType.values[map['type']],
    );
  }
}

extension CartItemExtension on CartItem {
  Map<String, dynamic> toMap() {
    return {
      'product': product.toMap(),
      'quantity': quantity,
      'selectedAddons': selectedAddons.map((a) => a.toMap()).toList(),
      'specialInstructions': specialInstructions,
    };
  }

  static CartItem fromMap(Map<dynamic, dynamic> map) {
    return CartItem(
      product: ProductExtension.fromMap(map['product']),
      quantity: map['quantity'],
      selectedAddons: (map['selectedAddons'] as List)
          .map((a) => ProductAddonExtension.fromMap(a))
          .toList(),
      specialInstructions: map['specialInstructions'],
    );
  }
}

extension OrderExtension on Order {
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'items': items.map((i) => i.toMap()).toList(),
      'total': total,
      'orderTime': orderTime.millisecondsSinceEpoch,
      'status': status.index,
      'deliveryAddress': deliveryAddress,
      'phoneNumber': phoneNumber,
      'notes': notes,
    };
  }

  static Order fromMap(Map<dynamic, dynamic> map) {
    return Order(
      id: map['id'],
      items: (map['items'] as List)
          .map((i) => CartItemExtension.fromMap(i))
          .toList(),
      total: map['total'],
      orderTime: DateTime.fromMillisecondsSinceEpoch(map['orderTime']),
      status: OrderStatus.values[map['status']],
      deliveryAddress: map['deliveryAddress'],
      phoneNumber: map['phoneNumber'],
      notes: map['notes'],
    );
  }
}