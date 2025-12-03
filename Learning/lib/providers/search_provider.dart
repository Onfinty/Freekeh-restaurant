// lib/providers/search_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:onfinty_store/models/product.dart';
import 'package:onfinty_store/services/hive_service.dart';

// Search query state
final searchQueryProvider = StateProvider<String>((ref) => '');

// Recent searches with Hive persistence
class RecentSearchesNotifier extends StateNotifier<List<String>> {
  RecentSearchesNotifier() : super([]) {
    _loadSearches();
  }

  void _loadSearches() {
    state = HiveService.loadRecentSearches();
  }

  Future<void> _saveSearches() async {
    await HiveService.saveRecentSearches(state);
  }

  void addSearch(String query) {
    if (query.trim().isEmpty) return;
    
    final trimmed = query.trim();
    state = [
      trimmed,
      ...state.where((s) => s != trimmed),
    ].take(10).toList();
    _saveSearches();
  }

  void removeSearch(String query) {
    state = state.where((s) => s != query).toList();
    _saveSearches();
  }

  void clearAll() {
    state = [];
    _saveSearches();
  }
}

final recentSearchesProvider = StateNotifierProvider<RecentSearchesNotifier, List<String>>((ref) {
  return RecentSearchesNotifier();
});

// Trending searches (mock data)
final trendingSearchesProvider = Provider<List<String>>((ref) => [
  'AR Glasses',
  'Quantum Headphones',
  'CyberWatch',
  'Neon Sneakers',
  'Gaming Accessories',
]);

// Search results provider
final searchResultsProvider = Provider<List<Product>>((ref) {
  final query = ref.watch(searchQueryProvider).toLowerCase().trim();
  
  if (query.isEmpty) {
    return [];
  }
  
  return mockProducts.where((product) {
    return product.title.toLowerCase().contains(query);
  }).toList();
});

// Sorting options
enum SortOption { newest, priceLowToHigh, priceHighToLow, rating }

final sortOptionProvider = StateProvider<SortOption>((ref) => SortOption.newest);

// Sorted search results
final sortedSearchResultsProvider = Provider<List<Product>>((ref) {
  final results = ref.watch(searchResultsProvider);
  final sortOption = ref.watch(sortOptionProvider);
  
  final sorted = List<Product>.from(results);
  
  switch (sortOption) {
    case SortOption.priceLowToHigh:
      sorted.sort((a, b) => a.price.compareTo(b.price));
      break;
    case SortOption.priceHighToLow:
      sorted.sort((a, b) => b.price.compareTo(a.price));
      break;
    case SortOption.rating:
      sorted.sort((a, b) => b.rating.compareTo(a.rating));
      break;
    case SortOption.newest:
      sorted.sort((a, b) => (b.isNew ? 1 : 0).compareTo(a.isNew ? 1 : 0));
      break;
  }
  
  return sorted;
});

// Loading state for search
final searchLoadingProvider = StateProvider<bool>((ref) => false);