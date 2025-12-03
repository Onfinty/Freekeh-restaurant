// lib/models/category.dart
import 'package:flutter/material.dart';

class Category {
  final String id;
  final String name;
  final IconData icon;
  final List<String> gradientColors; // hex strings

  Category({
    required this.id,
    required this.name,
    required this.icon,
    this.gradientColors = const ['#7E57C2', '#512DA8'],
  });
}

// Mock Categories
final List<Category> mockCategories = [
  Category(id: "electronics", name: "Electronics", icon: Icons.electrical_services),
  Category(id: "fashion", name: "Fashion", icon: Icons.checkroom),
  Category(id: "gaming", name: "Gaming", icon: Icons.sports_esports),
  Category(id: "home", name: "Home & Living", icon: Icons.home),
  Category(id: "arvr", name: "AR/VR", icon: Icons.view_in_ar),
  Category(id: "audio", name: "Audio", icon: Icons.headset),
  Category(id: "wearables", name: "Wearables", icon: Icons.watch),
  Category(id: "accessories", name: "Accessories", icon: Icons.devices_other),
];