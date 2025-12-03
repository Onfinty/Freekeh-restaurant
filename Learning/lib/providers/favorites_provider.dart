// lib/providers/favorites_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:onfinty_store/models/product.dart';
import 'package:onfinty_store/services/hive_service.dart';

class FavoritesNotifier extends StateNotifier<List<Product>> {
  FavoritesNotifier() : super([]) {
    _loadFavorites();
  }

  void _loadFavorites() {
    state = HiveService.loadFavorites();
  }

  Future<void> _saveFavorites() async {
    await HiveService.saveFavorites(state);
  }

  void toggleFavorite(Product product) {
    final isFavorite = state.any((p) => p.id == product.id);
    
    if (isFavorite) {
      state = state.where((p) => p.id != product.id).toList();
    } else {
      state = [...state, product];
    }
    _saveFavorites();
  }

  bool isFavorite(String productId) {
    return state.any((p) => p.id == productId);
  }

  void clearAll() {
    state = [];
    _saveFavorites();
  }
}

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, List<Product>>((ref) {
  return FavoritesNotifier();
});


// favorite counter provider
final favoriteCounterProvider = Provider<int>((ref) {
  final favorites = ref.watch(favoritesProvider);
  return favorites.length;
});