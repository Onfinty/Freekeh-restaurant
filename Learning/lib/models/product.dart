class Product {
  final String id;
  final String title;
  final double price;
  final String imageUrl;
  final double rating;
  final bool isNew;

  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.imageUrl,
    this.rating = 4.5,
    this.isNew = false,
  });
}

// Mock data
final List<Product> mockProducts = [
  Product(
    id: "1",
    title: "DragonFire Gaming Laptop 16",
    price: 1999.00,
    imageUrl: "https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=900",
    rating: 4.8,
  ),
  Product(
    id: "2",
    title: "Neon Pulse Sneakers",
    price: 189.99,
    imageUrl: "https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=800",
  ),
  Product(
    id: "3",
    title: "CyberWatch Pro",
    price: 599.00,
    imageUrl: "https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=800",
  ),
  Product(
    id: "4",
    title: "HoloGlass AR",
    price: 1299.00,
    imageUrl: "https://m.media-amazon.com/images/I/518WFzR2kGL._AC_UF894,1000_QL80_.jpg",
    isNew: true,
  ),
  Product(
    id: "5",
    title: "Vortex Gaming Mouse",
    price: 149.99,
    imageUrl: "https://m.media-amazon.com/images/I/61AcT0ZuO3L.jpg",
  ),
  Product(
    id: "6",
    title: "Infinity Lamp",
    price: 89.99,
    imageUrl: "https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=800",
  ),

  Product(
    id: "7",
    title: "Nebula RGB Mechanical Keyboard",
    price: 239.99,
    imageUrl: "https://www.alpheriorkeys.com/cdn/shop/products/IMG_6126_a8ea1270-f18f-45de-9ca4-723cec810138_1200x1200.jpg?v=1613079169",
    isNew: true,
  ),
  Product(
    id: "8",
    title: "GalaxyPad Mini Tablet",
    price: 499.99,
    imageUrl: "https://futureit.om/wp-content/uploads/2025/03/untitled_design_-_2023-08-02t132534.649.png",
  ),
  Product(
    id: "9",
    title: "AeroSound Portable Speaker",
    price: 129.99,
    imageUrl: "https://eg.jumia.is/unsafe/fit-in/500x500/filters:fill(white)/product/61/3496501/2.jpg?1885",
  ),
  Product(
    id: "10",
    title: "Nova Pro Gaming Chair",
    price: 349.99,
    imageUrl: "https://m.media-amazon.com/images/I/61bRW9x5fML._AC_UF894,1000_QL80_.jpg",
  ),
  Product(
    id: "11",
    title: "HyperBeam 4K Projector",
    price: 899.99,
    imageUrl: "https://d627f8f8.delivery.rocketcdn.me/media/Epson-EH-QL3000B-4K-HDR-High-Lumen-5.jpg",
    isNew: true,
  ),
  Product(
    id: "12",
    title: "Stellar Wireless Charger Pad",
    price: 79.99,
    imageUrl: "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQPiF9lc8NkYA0QXuK0NoPhzYrur_0gOIDmdQ&s",
  ),
  Product(
    id: "13",
    title: "Quantum X1 Headphones",
    price: 399.99,
    imageUrl: "https://vieta.es/cdn/shop/files/8431543120900.jpg?v=1760419557&width=1920",
    isNew: true,
  ),
  Product(
    id: "14",
    title: "Astra VR Controller",
    price: 249.99,
    imageUrl: "https://images.unsplash.com/photo-1511512578047-dfb367046420?w=900",
  ),
  Product(
    id: "15",
    title: "CloudSync External SSD 2TB",
    price: 159.99,
    imageUrl: "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRdMXT2FE6RJisbOncAYFBkyxusaCBi7CJTmg&s",
  ),
  Product(
    id: "16",
    title: "Photon Smart Bulb Pack (4 pcs)",
    price: 49.99,
    imageUrl: "https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=900",
  ),
];
