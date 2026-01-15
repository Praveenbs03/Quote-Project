import 'package:flutter/foundation.dart';
import '../models/collection.dart';
import '../models/quote.dart';
import '../services/supabase_service.dart';

class CollectionsProvider with ChangeNotifier {
  List<Collection> _collections = [];
  bool _isLoading = false;
  String? _error;

  List<Collection> get collections => _collections;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadCollections(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _collections = await SupabaseService.getCollections(userId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<Collection?> createCollection(String userId, String name) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final collection = await SupabaseService.createCollection(userId, name);
      _collections.add(collection);
      _isLoading = false;
      notifyListeners();
      return collection;
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> updateCollection(String collectionId, String name) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await SupabaseService.updateCollection(collectionId, name);
      final index = _collections.indexWhere((c) => c.id == collectionId);
      if (index != -1) {
        _collections[index] = _collections[index].copyWith(name: name);
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteCollection(String collectionId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await SupabaseService.deleteCollection(collectionId);
      _collections.removeWhere((c) => c.id == collectionId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> addQuoteToCollection(String collectionId, String quoteId) async {
    try {
      await SupabaseService.addQuoteToCollection(collectionId, quoteId);
      final index = _collections.indexWhere((c) => c.id == collectionId);
      if (index != -1) {
        final updatedIds = [..._collections[index].quoteIds, quoteId];
        _collections[index] = _collections[index].copyWith(quoteIds: updatedIds);
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeQuoteFromCollection(String collectionId, String quoteId) async {
    try {
      await SupabaseService.removeQuoteFromCollection(collectionId, quoteId);
      final index = _collections.indexWhere((c) => c.id == collectionId);
      if (index != -1) {
        final updatedIds = _collections[index].quoteIds.where((id) => id != quoteId).toList();
        _collections[index] = _collections[index].copyWith(quoteIds: updatedIds);
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<List<Quote>> getCollectionQuotes(String collectionId) async {
    try {
      return await SupabaseService.getCollectionQuotes(collectionId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }
}
