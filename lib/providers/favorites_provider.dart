import 'package:flutter/foundation.dart';
import '../models/quote.dart';
import '../services/supabase_service.dart';

class FavoritesProvider with ChangeNotifier {
  List<Quote> _favorites = [];
  Set<String> _favoriteIds = {};
  bool _isLoading = false;
  String? _error;

  List<Quote> get favorites => _favorites;
  Set<String> get favoriteIds => _favoriteIds;
  bool get isLoading => _isLoading;
  String? get error => _error;

  bool isFavorite(String quoteId) {
    return _favoriteIds.contains(quoteId);
  }

  Future<void> loadFavorites(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _favorites = await SupabaseService.getFavorites(userId);
      _favoriteIds = _favorites.map((q) => q.id).toSet();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<bool> toggleFavorite(String userId, Quote quote) async {
    try {
      if (isFavorite(quote.id)) {
        await SupabaseService.removeFromFavorites(userId, quote.id);
        _favorites.removeWhere((q) => q.id == quote.id);
        _favoriteIds.remove(quote.id);
      } else {
        await SupabaseService.addToFavorites(userId, quote.id);
        _favorites.add(quote);
        _favoriteIds.add(quote.id);
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> checkFavoriteStatus(String userId, List<String> quoteIds) async {
    try {
      for (final quoteId in quoteIds) {
        final isFav = await SupabaseService.isFavorite(userId, quoteId);
        if (isFav) {
          _favoriteIds.add(quoteId);
        }
      }
      notifyListeners();
    } catch (e) {
      // Silent fail for background check
    }
  }
}
