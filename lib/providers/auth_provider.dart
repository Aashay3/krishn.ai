import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../services/database_service.dart';

/// Provider for managing authentication state
class AuthProvider with ChangeNotifier {
  final StorageService _storageService = StorageService();
  final DatabaseService _databaseService = DatabaseService();

  static const String _isLoggedInKey = 'is_logged_in';
  static const String _spiritualNameKey = 'spiritual_name';

  bool _isLoggedIn = false;
  bool _isLoading = true;
  String _userName = '';
  String _spiritualName = '';

  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String get userName => _userName;
  String get spiritualName => _spiritualName;

  /// Initialize auth state from storage
  Future<void> init() async {
    await _storageService.init();

    // Load user name from SQLite database
    final savedName = await _databaseService.getUserName();
    if (savedName != null && savedName.isNotEmpty) {
      _userName = savedName;
      _isLoggedIn = true;
    } else {
      // Fallback to SharedPreferences for backward compatibility
      final loggedIn = await _storageService.loadString(_isLoggedInKey);
      _isLoggedIn = loggedIn == 'true';
    }

    if (_isLoggedIn) {
      _spiritualName = await _storageService.loadString(_spiritualNameKey) ?? 'Devotee of Krishna';
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Sign in with a spiritual name
  Future<void> signIn({required String name, String? spiritualName}) async {
    _userName = name;
    _spiritualName = spiritualName ?? 'Seeker of Wisdom';
    _isLoggedIn = true;

    // Save to SQLite database
    await _databaseService.saveUserName(name);

    // Also save to SharedPreferences for backward compatibility
    await _storageService.saveString(_isLoggedInKey, 'true');
    await _storageService.saveString(_spiritualNameKey, _spiritualName);

    notifyListeners();
  }

  /// Sign out and clear all user data
  Future<void> signOut() async {
    _isLoggedIn = false;
    _userName = '';
    _spiritualName = '';

    await _storageService.saveString(_isLoggedInKey, 'false');
    await _storageService.clearChatHistory();

    notifyListeners();
  }

  /// Update user profile
  Future<void> updateProfile({String? name, String? spiritualName}) async {
    if (name != null) {
      _userName = name;
      // Save to SQLite database
      await _databaseService.saveUserName(name);
    }
    if (spiritualName != null) {
      _spiritualName = spiritualName;
      await _storageService.saveString(_spiritualNameKey, spiritualName);
    }
    notifyListeners();
  }
}
