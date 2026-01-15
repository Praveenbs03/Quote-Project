import 'package:flutter/foundation.dart';
import '../models/quote.dart';
import '../services/supabase_service.dart';
import '../constants/app_constants.dart';

class QuotesProvider with ChangeNotifier {
  List<Quote> _quotes = [];
  Quote? _quoteOfTheDay;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  int _currentPage = 0;
  String? _selectedCategory;
  String? _searchQuery;
  String? _authorQuery;
  bool _hasMore = true;

  List<Quote> get quotes => _quotes;
  Quote? get quoteOfTheDay => _quoteOfTheDay;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  String? get selectedCategory => _selectedCategory;
  String? get searchQuery => _searchQuery;
  String? get authorQuery => _authorQuery;
  bool get hasMore => _hasMore;

  Future<void> loadQuotes({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 0;
      _quotes = [];
      _hasMore = true;
    }

    if (!_hasMore && !refresh) return;

    _isLoading = refresh;
    _isLoadingMore = !refresh;
    _error = null;
    notifyListeners();

    try {
      final newQuotes = await SupabaseService.getQuotes(
        page: _currentPage,
        limit: AppConstants.quotesPerPage,
        category: _selectedCategory,
        searchQuery: _searchQuery,
        authorQuery: _authorQuery,
      );

      if (refresh) {
        _quotes = newQuotes;
      } else {
        _quotes.addAll(newQuotes);
      }

      _hasMore = newQuotes.length == AppConstants.quotesPerPage;
      _currentPage++;

      _isLoading = false;
      _isLoadingMore = false;
      _error = null;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _isLoadingMore = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadQuoteOfTheDay() async {
    try {
      _quoteOfTheDay = await SupabaseService.getQuoteOfTheDay();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> filterByCategory(String? category) async {
    _selectedCategory = category;
    await loadQuotes(refresh: true);
  }

  Future<void> searchQuotes(String? query) async {
    _searchQuery = query;
    await loadQuotes(refresh: true);
  }

  Future<void> searchByAuthor(String? query) async {
    _authorQuery = query;
    await loadQuotes(refresh: true);
  }

  void clearFilters() {
    _selectedCategory = null;
    _searchQuery = null;
    _authorQuery = null;
    notifyListeners();
  }
}
