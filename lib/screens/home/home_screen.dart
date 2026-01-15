import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/quotes_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/theme_provider.dart';
import '../../constants/app_strings.dart';
import '../../constants/app_constants.dart';
import '../../models/quote.dart';
import '../../widgets/quote_card.dart';
import '../../widgets/quote_of_the_day_card.dart';
import '../favorites/favorites_screen.dart';
import '../collections/collections_screen.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_screen.dart';
import '../quote_detail/quote_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadData();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final quotesProvider = Provider.of<QuotesProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final favoritesProvider = Provider.of<FavoritesProvider>(context, listen: false);

    await quotesProvider.loadQuoteOfTheDay();
    await quotesProvider.loadQuotes(refresh: true);

    if (authProvider.isAuthenticated) {
      await favoritesProvider.loadFavorites(authProvider.user!.id);
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      final quotesProvider = Provider.of<QuotesProvider>(context, listen: false);
      if (!quotesProvider.isLoadingMore && quotesProvider.hasMore) {
        quotesProvider.loadQuotes();
      }
    }
  }

  void _onQuoteTap(Quote quote) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuoteDetailScreen(quote: quote),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final accentColor = themeProvider.accentColorValue;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildHomeTab(),
          const FavoritesScreen(),
          const CollectionsScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: accentColor),
            label: 'Home',
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite, color: accentColor),
            label: AppStrings.favorites,
          ),
          NavigationDestination(
            icon: const Icon(Icons.collections_outlined),
            selectedIcon: Icon(Icons.collections, color: accentColor),
            label: AppStrings.collections,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: accentColor),
            label: AppStrings.profile,
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab() {
    return RefreshIndicator(
      onRefresh: () async {
        final quotesProvider = Provider.of<QuotesProvider>(context, listen: false);
        await quotesProvider.loadQuotes(refresh: true);
        await quotesProvider.loadQuoteOfTheDay();
      },
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverAppBar(
            floating: true,
            pinned: true,
            title: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Provider.of<ThemeProvider>(context, listen: false)
                        .accentColorValue
                        .withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.lock,
                    size: 20,
                    color: Provider.of<ThemeProvider>(context, listen: false)
                        .accentColorValue,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(AppConstants.appName),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search),
                onPressed: () {
                  // TODO: Implement search
                },
              ),
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SettingsScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quote of the Day
                  Consumer<QuotesProvider>(
                    builder: (context, quotesProvider, _) {
                      if (quotesProvider.quoteOfTheDay != null) {
                        return QuoteOfTheDayCard(
                          quote: quotesProvider.quoteOfTheDay!,
                          onTap: () => _onQuoteTap(quotesProvider.quoteOfTheDay!),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                  const SizedBox(height: 24),
                  
                  // Categories
                  Text(
                    AppStrings.categories,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: AppConstants.categories.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return _buildCategoryChip('All', null);
                        }
                        return _buildCategoryChip(
                          AppConstants.categories[index - 1],
                          AppConstants.categories[index - 1],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Browse Quotes
                  Text(
                    AppStrings.browseQuotes,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Quotes List
          Consumer<QuotesProvider>(
            builder: (context, quotesProvider, _) {
              if (quotesProvider.isLoading && quotesProvider.quotes.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              // Show error message if there's an error
              if (quotesProvider.error != null) {
                return SliverFillRemaining(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 64,
                            color: Colors.red[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Error Loading Quotes',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.red[700],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            quotesProvider.error!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[700],
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: () {
                              quotesProvider.loadQuotes(refresh: true);
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              if (quotesProvider.quotes.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.format_quote,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          AppStrings.noQuotesFound,
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index < quotesProvider.quotes.length) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: QuoteCard(
                          quote: quotesProvider.quotes[index],
                          onTap: () => _onQuoteTap(quotesProvider.quotes[index]),
                        ),
                      );
                    } else if (quotesProvider.isLoadingMore) {
                      return const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                  childCount: quotesProvider.quotes.length +
                      (quotesProvider.isLoadingMore ? 1 : 0),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, String? category) {
    return Consumer<QuotesProvider>(
      builder: (context, quotesProvider, _) {
        final isSelected = quotesProvider.selectedCategory == category;
        final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
        final accentColor = themeProvider.accentColorValue;

        return Padding(
          padding: const EdgeInsets.only(right: 8.0),
          child: FilterChip(
            label: Text(label),
            selected: isSelected,
            onSelected: (selected) {
              quotesProvider.filterByCategory(category);
            },
            selectedColor: accentColor.withOpacity(0.2),
            checkmarkColor: accentColor,
            labelStyle: TextStyle(
              color: isSelected ? accentColor : null,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        );
      },
    );
  }
}
