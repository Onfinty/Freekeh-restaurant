// lib/screens/search_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onfinty_store/constants/app_constants.dart';
import 'package:onfinty_store/models/category.dart';
import 'package:onfinty_store/models/product.dart';
import 'package:onfinty_store/providers/search_provider.dart';
import 'package:onfinty_store/widgets/product_card.dart';
import 'package:onfinty_store/widgets/recent_search_chip.dart';
import 'package:onfinty_store/widgets/sorting_chip.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        ref.read(searchLoadingProvider.notifier).state = false;
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _handleSearch(String query) {
    ref.read(searchQueryProvider.notifier).state = query;
    ref.read(searchLoadingProvider.notifier).state = true;
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        ref.read(searchLoadingProvider.notifier).state = false;
      }
    });
  }

  void _selectSuggestion(String suggestion) {
    _searchController.text = suggestion;
    _handleSearch(suggestion);
    ref.read(recentSearchesProvider.notifier).addSearch(suggestion);
    _searchFocusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final searchQuery = ref.watch(searchQueryProvider);
    final searchResults = ref.watch(sortedSearchResultsProvider);
    final isLoading = ref.watch(searchLoadingProvider);
    final recentSearches = ref.watch(recentSearchesProvider);
    final trendingSearches = ref.watch(trendingSearchesProvider);
    final currentSort = ref.watch(sortOptionProvider);

    final size = MediaQuery.of(context).size;
    final crossAxisCount = size.width > 600 ? 3 : 2;

    return Scaffold(
      backgroundColor: AppConstants.darkBg,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppConstants.darkBg,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                        icon: Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                        ),
                        onPressed: () => context.pop(),
                      )
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideX(begin: -0.3, end: 0),
                  const SizedBox(width: 8),
                  Expanded(
                    child:
                        Container(
                              decoration: BoxDecoration(
                                color: AppConstants.darkBg,
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: AppConstants.primaryViolet.withOpacity(
                                    0.3,
                                  ),
                                  width: 2,
                                ),
                              ),
                              child: TextField(
                                controller: _searchController,
                                focusNode: _searchFocusNode,
                                autofocus: true,
                                style: AppConstants.bodyMedium(context),
                                decoration: InputDecoration(
                                  hintText: 'Search products...',
                                  hintStyle: AppConstants.bodyMedium(
                                    context,
                                  ).copyWith(color: AppConstants.textSecondary),
                                  prefixIcon: Icon(
                                    Icons.search,
                                    color: AppConstants.primaryViolet,
                                  ),
                                  suffixIcon: searchQuery.isNotEmpty
                                      ? IconButton(
                                          icon: Icon(
                                            Icons.clear,
                                            color: AppConstants.textSecondary,
                                          ),
                                          onPressed: () {
                                            _searchController.clear();
                                            _handleSearch('');
                                          },
                                        )
                                      : null,
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 16,
                                  ),
                                ),
                                onChanged: _handleSearch,
                                onSubmitted: (query) {
                                  ref
                                      .read(recentSearchesProvider.notifier)
                                      .addSearch(query);
                                  _searchFocusNode.unfocus();
                                },
                              ),
                            )
                            .animate()
                            .fadeIn(delay: 100.ms, duration: 600.ms)
                            .slideX(begin: 0.3, end: 0),
                  ),
                ],
              ),
            ),
            if (searchQuery.isNotEmpty && searchResults.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                color: AppConstants.darkBg,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      SortingChip(
                        label: "Newest",
                        isSelected: currentSort == SortOption.newest,
                        onTap: () =>
                            ref.read(sortOptionProvider.notifier).state =
                                SortOption.newest,
                      ),
                      const SizedBox(width: 12),
                      SortingChip(
                        label: "Price: Low to High",
                        isSelected: currentSort == SortOption.priceLowToHigh,
                        onTap: () =>
                            ref.read(sortOptionProvider.notifier).state =
                                SortOption.priceLowToHigh,
                      ),
                      const SizedBox(width: 12),
                      SortingChip(
                        label: "Price: High to Low",
                        isSelected: currentSort == SortOption.priceHighToLow,
                        onTap: () =>
                            ref.read(sortOptionProvider.notifier).state =
                                SortOption.priceHighToLow,
                      ),
                      const SizedBox(width: 12),
                      SortingChip(
                        label: "Top Rated",
                        isSelected: currentSort == SortOption.rating,
                        onTap: () =>
                            ref.read(sortOptionProvider.notifier).state =
                                SortOption.rating,
                      ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: searchQuery.isEmpty
                  ? _buildSuggestionsView(recentSearches, trendingSearches)
                  : _buildSearchResults(
                      context,
                      searchResults,
                      isLoading,
                      crossAxisCount,
                      
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionsView(
    List<String> recentSearches,
    List<String> trendingSearches,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (recentSearches.isNotEmpty) ...[
            Row(
              children: [
                Icon(
                  Icons.history,
                  color: AppConstants.primaryViolet,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Recent Searches',
                  style: AppConstants.headlineMedium(context),
                ),
              ],
            ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.2, end: 0),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: recentSearches.asMap().entries.map((entry) {
                final index = entry.key;
                final search = entry.value;
                return RecentSearchChip(
                      label: search,
                      onTap: () => _selectSuggestion(search),
                      onDelete: () => ref
                          .read(recentSearchesProvider.notifier)
                          .removeSearch(search),
                    )
                    .animate(delay: (index * 50).ms)
                    .fadeIn(duration: 400.ms)
                    .scale(
                      begin: const Offset(0.8, 0.8),
                      end: const Offset(1.0, 1.0),
                    );
              }).toList(),
            ),
            const SizedBox(height: 32),
          ],
          Row(
                children: [
                  Icon(
                    Icons.trending_up,
                    color: AppConstants.primaryViolet,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Trending Now',
                    style: AppConstants.headlineMedium(context),
                  ),
                ],
              )
              .animate(delay: 200.ms)
              .fadeIn(duration: 600.ms)
              .slideX(begin: -0.2, end: 0),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: trendingSearches.asMap().entries.map((entry) {
              final index = entry.key;
              final search = entry.value;
              return RecentSearchChip(
                    label: search,
                    icon: Icons.local_fire_department,
                    onTap: () => _selectSuggestion(search),
                  )
                  .animate(delay: (300 + index * 50).ms)
                  .fadeIn(duration: 400.ms)
                  .scale(
                    begin: const Offset(0.8, 0.8),
                    end: const Offset(1.0, 1.0),
                  );
            }).toList(),
          ),
          const SizedBox(height: 32),
          Text('Browse Categories', style: AppConstants.headlineMedium(context))
              .animate(delay: 400.ms)
              .fadeIn(duration: 600.ms)
              .slideX(begin: -0.2, end: 0),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 2.5,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: mockCategories.take(4).length,
            itemBuilder: (context, index) {
              final category = mockCategories[index];
              return GestureDetector(
                onTap: () =>
                    context.push('/category/${category.id}', extra: category),
                child:
                    Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: category.gradientColors
                                  .map(
                                    (c) => Color(
                                      int.parse(c.replaceFirst('#', '0xFF')),
                                    ),
                                  )
                                  .toList(),
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppConstants.primaryViolet.withOpacity(
                                  0.3,
                                ),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                category.icon,
                                color: Colors.white,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                category.name,
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        )
                        .animate(delay: (500 + index * 50).ms)
                        .fadeIn(duration: 600.ms)
                        .scale(
                          begin: const Offset(0.9, 0.9),
                          end: const Offset(1.0, 1.0),
                        ),
              );
            },
          ),
        ],
      ),
    );
  }
}
Widget _buildSearchResults(
  BuildContext context,
  List<Product> results,
  bool isLoading,
  int crossAxisCount,
) {
  if (isLoading) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: MasonryGridView.count(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        itemCount: 6,
        physics: const BouncingScrollPhysics(),
        shrinkWrap: true,
        itemBuilder: (context, index) {
          return ProductCard(
            product: mockProducts[index % mockProducts.length],
            isLoading: true,
          );
        },
      ),
    );
  }

  if (results.isEmpty) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 100, color: AppConstants.textSecondary),
          const SizedBox(height: 20),
          Text('No Results Found', style: AppConstants.titleLarge(context)),
        ],
      ),
    );
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          '${results.length} Results Found',
          style: AppConstants.titleLarge(context)
              .copyWith(color: AppConstants.primaryViolet),
        ),
      ),

      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: MasonryGridView.count(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            itemCount: results.length,
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, index) {
              final product = results[index];
              return ProductCard(
                product: product,
                isLoading: false,
                onTap: () => context.push(
                  '/product/${product.id}',
                  extra: product,
                ),
              );
            },
          ),
        ),
      ),
    ],
  );
}
