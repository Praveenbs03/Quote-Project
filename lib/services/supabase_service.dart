import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/app_constants.dart';
import '../models/quote.dart';
import '../models/user_profile.dart';
import '../models/collection.dart';

class SupabaseService {
  static SupabaseClient? _client;
  
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: AppConstants.supabaseUrl,
      anonKey: AppConstants.supabaseAnonKey,
    );
    _client = Supabase.instance.client;
  }
  
  static SupabaseClient get client {
    if (_client == null) {
      throw Exception('Supabase not initialized. Call SupabaseService.initialize() first.');
    }
    return _client!;
  }
  
  // Auth Methods
  //  static Future<AuthResponse> signUp(
  //   String email,
  //   String password, {
  //   String? name,
  // }) async {
  //   // ❌ DO NOT create profile here
  //   // ✅ DB trigger will auto-create user_profiles row
  //   return await client.auth.signUp(
  //     email: email,
  //     password: password,
  //     data: name != null ? {'name': name} : null,
  //   );
  // }

  // static Future<AuthResponse> signIn(
  //     String email, String password) async {
  //   return await client.auth.signInWithPassword(
  //     email: email,
  //     password: password,
  //   );
  // }
  static Future<AuthResponse> signUp(String email, String password, {String? name}) async {
    final response = await client.auth.signUp(
      email: email,
      password: password,
      data: name != null ? {'name': name} : null,
    );
    
    // Create user profile if user was created
    if (response.user != null) {
      try {
        await createUserProfile(response.user!.id, email, name ?? '');
      } catch (e) {
        // Profile might already exist, ignore the error
        // or handle it gracefully
      }
    }
    
    return response;
  }
  
  static Future<AuthResponse> signIn(String email, String password) async {
    return await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }
  
  static Future<void> signOut() async {
    await client.auth.signOut();
  }
  
  static Future<void> resetPassword(String email) async {
    await client.auth.resetPasswordForEmail(email);
  }
  
  static User? get currentUser => client.auth.currentUser;
  
  static Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;
  
  // User Profile Methods
  static Future<void> createUserProfile(String userId, String email, String name) async {
    // Use upsert to handle case where profile might already exist
    await client.from('user_profiles').upsert({
      'id': userId,
      'email': email,
      'name': name,
    });
  }
  
  static Future<UserProfile?> getUserProfile(String userId) async {
    try {
      final response = await client
          .from('user_profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      
      if (response == null) return null;
      return UserProfile.fromJson(response);
    } catch (e) {
      return null;
    }
  }
  
  static Future<void> updateUserProfile(String userId, {String? name, String? avatarUrl}) async {
    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name;
    if (avatarUrl != null) updates['avatar_url'] = avatarUrl;
    updates['updated_at'] = DateTime.now().toIso8601String();
    
    await client
        .from('user_profiles')
        .update(updates)
        .eq('id', userId);
  }
  
  // Quote Methods
  static Future<List<Quote>> getQuotes({
    int page = 0,
    int limit = AppConstants.quotesPerPage,
    String? category,
    String? searchQuery,
    String? authorQuery,
  }) async {
    try {
      var query = client.from('quotes').select();
      
      if (category != null && category.isNotEmpty) {
        query = query.eq('category', category);
      }
      
      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query.ilike('text', '%$searchQuery%');
      }
      
      if (authorQuery != null && authorQuery.isNotEmpty) {
        query = query.ilike('author', '%$authorQuery%');
      }
      
      final response = await query
          .order('created_at', ascending: false)
          .range(page * limit, (page + 1) * limit - 1);
      
      final List<dynamic> data = response;
      return data.map((json) => Quote.fromJson(Map<String, dynamic>.from(json))).toList();
    } catch (e) {
      // Check if it's a 404 error (table doesn't exist) or PostgrestException
      final errorString = e.toString().toLowerCase();
      
      if (errorString.contains('404') || 
          errorString.contains('not found') ||
          (errorString.contains('relation') && errorString.contains('does not exist')) ||
          (e is PostgrestException && e.code == 'PGRST116')) {
        throw Exception(
          'DATABASE SETUP REQUIRED!\n\n'
          'The quotes table does not exist in your Supabase database.\n\n'
          'To fix this:\n'
          '1. Go to: https://supabase.com/dashboard/project/jdvnbziasstrwlkukfui\n'
          '2. Click "SQL Editor" in the left sidebar\n'
          '3. Click "New query"\n'
          '4. Open and copy ALL content from: database/schema.sql\n'
          '5. Paste it into the SQL Editor and click "Run"\n'
          '6. Create another new query\n'
          '7. Open and copy ALL content from: database/seed_quotes.sql\n'
          '8. Paste it into the SQL Editor and click "Run"\n'
          '9. Verify: Go to "Table Editor" → you should see "quotes" table with data\n\n'
          'After this, restart the app and quotes will load!'
        );
      }
      rethrow;
    }
  }
  
  static Future<Quote?> getQuoteById(String id) async {
    try {
      final response = await client
          .from('quotes')
          .select()
          .eq('id', id)
          .maybeSingle();
      
      if (response == null) return null;
      return Quote.fromJson(response);
    } catch (e) {
      return null;
    }
  }
  
  static Future<Quote?> getQuoteOfTheDay() async {
    try {
      // Get a quote based on the day of the year
      final dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
      
      final response = await client
          .from('quotes')
          .select()
          .range(dayOfYear % 100, dayOfYear % 100)
          .limit(1)
          .maybeSingle();
      
      if (response == null) return null;
      return Quote.fromJson(response);
    } catch (e) {
      return null;
    }
  }
  
  // Favorites Methods
  static Future<void> addToFavorites(String userId, String quoteId) async {
    await client.from('user_favorites').insert({
      'user_id': userId,
      'quote_id': quoteId,
    });
  }
  
  static Future<void> removeFromFavorites(String userId, String quoteId) async {
    await client
        .from('user_favorites')
        .delete()
        .eq('user_id', userId)
        .eq('quote_id', quoteId);
  }
  
  static Future<bool> isFavorite(String userId, String quoteId) async {
    final response = await client
        .from('user_favorites')
        .select()
        .eq('user_id', userId)
        .eq('quote_id', quoteId)
        .maybeSingle();
    
    return response != null;
  }
  
  static Future<List<Quote>> getFavorites(String userId) async {
    final response = await client
        .from('user_favorites')
        .select('quotes(*)')
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    
    final List<dynamic> data = response;
    return data
        .map((item) {
          final itemMap = Map<String, dynamic>.from(item);
          return Quote.fromJson(Map<String, dynamic>.from(itemMap['quotes']));
        })
        .toList();
  }
  
  // Collections Methods
  static Future<List<Collection>> getCollections(String userId) async {
    final response = await client
        .from('collections')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    
    final List<dynamic> data = response;
    return data.map((json) => Collection.fromJson(Map<String, dynamic>.from(json))).toList();
  }
  
  static Future<Collection> createCollection(String userId, String name) async {
    final response = await client.from('collections').insert({
      'user_id': userId,
      'name': name,
    }).select().single();
    
    return Collection.fromJson(Map<String, dynamic>.from(response));
  }
  
  static Future<void> updateCollection(String collectionId, String name) async {
    await client
        .from('collections')
        .update({
          'name': name,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', collectionId);
  }
  
  static Future<void> deleteCollection(String collectionId) async {
    await client.from('collections').delete().eq('id', collectionId);
  }
  
  static Future<void> addQuoteToCollection(String collectionId, String quoteId) async {
    // Get current collection
    final collectionResponse = await client
        .from('collections')
        .select()
        .eq('id', collectionId)
        .single();
    
    final collection = Collection.fromJson(Map<String, dynamic>.from(collectionResponse));
    final updatedQuoteIds = [...collection.quoteIds, quoteId];
    
    await client
        .from('collections')
        .update({
          'quote_ids': updatedQuoteIds,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', collectionId);
  }
  
  static Future<void> removeQuoteFromCollection(String collectionId, String quoteId) async {
    // Get current collection
    final collectionResponse = await client
        .from('collections')
        .select()
        .eq('id', collectionId)
        .single();
    
    final collection = Collection.fromJson(Map<String, dynamic>.from(collectionResponse));
    final updatedQuoteIds = collection.quoteIds.where((id) => id != quoteId).toList();
    
    await client
        .from('collections')
        .update({
          'quote_ids': updatedQuoteIds,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', collectionId);
  }
  
  static Future<List<Quote>> getCollectionQuotes(String collectionId) async {
    final collectionResponse = await client
        .from('collections')
        .select()
        .eq('id', collectionId)
        .single();
    
    final collection = Collection.fromJson(Map<String, dynamic>.from(collectionResponse));
    
    if (collection.quoteIds.isEmpty) return [];
    
    final response = await client
        .from('quotes')
        .select()
        .inFilter('id', collection.quoteIds);
    
    final List<dynamic> data = response;
    return data.map((json) => Quote.fromJson(Map<String, dynamic>.from(json))).toList();
  }
}
