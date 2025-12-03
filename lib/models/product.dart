// lib/models/product.dart

class Product {
  final String id;
  final String title;
  final double price;
  final String imageUrl;
  final String description;
  final String category;
  final List<String> ingredients;
  final int preparationTime; // بالدقائق
  final bool isPopular;
  final double rating;
  final int reviewCount;

  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.imageUrl,
    required this.description,
    required this.category,
    required this.ingredients,
    this.preparationTime = 15,
    this.isPopular = false,
    this.rating = 4.5,
    this.reviewCount = 0,
  });

  Product copyWith({
    String? id,
    String? title,
    double? price,
    String? imageUrl,
    String? description,
    String? category,
    List<String>? ingredients,
    int? preparationTime,
    bool? isPopular,
    double? rating,
    int? reviewCount,
  }) {
    return Product(
      id: id ?? this.id,
      title: title ?? this.title,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      category: category ?? this.category,
      ingredients: ingredients ?? this.ingredients,
      preparationTime: preparationTime ?? this.preparationTime,
      isPopular: isPopular ?? this.isPopular,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
    );
  }
}

// الإضافات المتاحة
class ProductAddon {
  final String id;
  final String name;
  final double price;
  final String imageUrl;
  final AddonType type;

  ProductAddon({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.type,
  });
}

enum AddonType {
  drink, // مشروبات
  sauce, // صلصات
  side, // أطباق جانبية
  extra, // إضافات
}

// عنصر في السلة
class CartItem {
  final Product product;
  int quantity;
  final List<ProductAddon> selectedAddons;
  final String? specialInstructions;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.selectedAddons = const [],
    this.specialInstructions,
  });

  double get totalPrice {
    double addonsPrice = selectedAddons.fold(
      0,
      (sum, addon) => sum + addon.price,
    );
    return (product.price + addonsPrice) * quantity;
  }

  CartItem copyWith({
    Product? product,
    int? quantity,
    List<ProductAddon>? selectedAddons,
    String? specialInstructions,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      selectedAddons: selectedAddons ?? this.selectedAddons,
      specialInstructions: specialInstructions ?? this.specialInstructions,
    );
  }
}

// بيانات تجريبية
final List<ProductAddon> availableAddons = [
  ProductAddon(
    id: "addon_1",
    name: "بيبسي",
    price: 15,
    imageUrl: "assets/photos/pepsi.png",
    type: AddonType.drink,
  ),
  ProductAddon(
    id: "addon_2",
    name: "كولا",
    price: 15,
    imageUrl: "assets/photos/cola.jpeg",
    type: AddonType.drink,
  ),
  ProductAddon(
    id: "addon_3",
    name: "ثوميه",
    price: 10,
    imageUrl: "assets/photos/garlic.png",
    type: AddonType.sauce,
  ),
  ProductAddon(
    id: "addon_4",
    name: "كاتشب",
    price: 5,
    imageUrl: "assets/photos/ketchup.png",
    type: AddonType.sauce,
  ),
  ProductAddon(
    id: "addon_6",
    name: "بطاطس مقلية",
    price: 25,
    imageUrl: "assets/photos/fries.jpg",
    type: AddonType.side,
  ),
  ProductAddon(
    id: "addon_7",
    name: "خبز إضافي",
    price: 10,
    imageUrl: "assets/photos/bread.jpg",
    type: AddonType.extra,
  ),
];

final List<Product> mockProducts = [
  Product(
    id: "1",
    title: "بروستد سبايسي",
    price: 300,
    imageUrl: "assets/photos/Broasted-Spicy.webp",
    description:
        "دجاج بروستد طازج مع خلطة التوابل السورية الأصلية، مقرمش من الخارج وطري من الداخل",
    category: "وجبات رئيسية",
    ingredients: ["دجاج طازج", "توابل سورية", "زيت نباتي", "ثوم", "ليمون"],
    preparationTime: 20,
    isPopular: true,
    rating: 4.8,
    reviewCount: 145,
  ),
  Product(
    id: "2",
    title: "شاورما دجاج",
    price: 250,
    imageUrl: "assets/photos/Shwarma.jpg",
    description: "شاورما دجاج سورية أصيلة مع الخضار الطازجة والثوم والمخللات",
    category: "وجبات رئيسية",
    ingredients: ["دجاج مشوي", "خبز", "صلصة الثوم", "مخللات", "بطاطس"],
    preparationTime: 15,
    isPopular: true,
    rating: 4.9,
    reviewCount: 203,
  ),
  Product(
    id: "3",
    title: "فلافل سورية",
    price: 150,
    imageUrl: "assets/photos/flafel.jpg",
    description: "فلافل طازجة محضرة يومياً مع الطحينة والخضار",
    category: "وجبات خفيفة",
    ingredients: ["حمص", "بقدونس", "كزبرة", "بصل", "ثوم", "طحينة"],
    preparationTime: 10,
    isPopular: false,
    rating: 4.6,
    reviewCount: 89,
  ),
  Product(
    id: "4",
    title: "فتة مكدوس",
    price: 280,
    imageUrl: "assets/photos/fatta.jpg",
    description: "فتة سورية تقليدية مع المكدوس والحمص واللبن",
    category: "وجبات رئيسية",
    ingredients: ["مكدوس", "حمص", "لبن", "خبز محمص", "صنوبر"],
    preparationTime: 25,
    isPopular: true,
    rating: 4.7,
    reviewCount: 112,
  ),
  Product(
    id: "5",
    title: "كبة مقلية",
    price: 200,
    imageUrl: "assets/photos/kappa.jpg",
    description: "كبة سورية محشوة باللحم والصنوبر مقلية بإتقان",
    category: "مقبلات",
    ingredients: ["برغل", "لحم", "صنوبر", "بصل", "بهارات"],
    preparationTime: 20,
    isPopular: false,
    rating: 4.5,
    reviewCount: 67,
  ),
  Product(
    id: "6",
    title: "مسخن دجاج",
    price: 320,
    imageUrl: "assets/photos/messakhan.jpg",
    description: "مسخن دجاج فلسطيني بالسماق والبصل المكرمل",
    category: "وجبات رئيسية",
    ingredients: ["دجاج", "خبز طابون", "بصل", "سماق", "زيت زيتون", "صنوبر"],
    preparationTime: 30,
    isPopular: true,
    rating: 4.9,
    reviewCount: 178,
  ),
];
