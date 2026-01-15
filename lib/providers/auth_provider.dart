import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import '../models/user_profile.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  UserProfile? _userProfile;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  UserProfile? get userProfile => _userProfile;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    _initialize();
  }

  Future<void> _initialize() async {
    _user = SupabaseService.currentUser;
    if (_user != null) {
      await loadUserProfile();
    }
    notifyListeners();

    // Listen to auth state changes
    SupabaseService.authStateChanges.listen((AuthState state) {
      _user = state.session?.user;
      if (_user != null) {
        loadUserProfile();
      } else {
        _userProfile = null;
        notifyListeners();
      }
    });
  }

  Future<void> loadUserProfile() async {
    if (_user == null) return;
    
    try {
      _userProfile = await SupabaseService.getUserProfile(_user!.id);
      
      // If profile doesn't exist, create it
      if (_userProfile == null && _user != null) {
        try {
          await SupabaseService.createUserProfile(
            _user!.id,
            _user!.email ?? '',
            _user!.userMetadata?['name'] ?? '',
          );
          _userProfile = await SupabaseService.getUserProfile(_user!.id);
        } catch (e) {
          // Profile creation failed, but don't block the flow
        }
      }
      
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<bool> signUp(String email, String password, {String? name}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await SupabaseService.signUp(email, password, name: name);
      if (response.user != null) {
        _user = response.user;
        await loadUserProfile();
        _isLoading = false;
        notifyListeners();
        return true;
      }
      _isLoading = false;
      _error = 'Failed to create account';
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await SupabaseService.signIn(email, password);
      if (response.user != null) {
        _user = response.user;
        await loadUserProfile();
        _isLoading = false;
        notifyListeners();
        return true;
      }
      _isLoading = false;
      _error = 'Invalid credentials';
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      await SupabaseService.signOut();
      _user = null;
      _userProfile = null;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<bool> resetPassword(String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await SupabaseService.resetPassword(email);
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

  Future<bool> updateProfile({String? name, String? avatarUrl}) async {
    if (_user == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await SupabaseService.updateUserProfile(
        _user!.id,
        name: name,
        avatarUrl: avatarUrl,
      );
      await loadUserProfile();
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

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
