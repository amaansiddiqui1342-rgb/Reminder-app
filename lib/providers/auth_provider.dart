import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

/// Provider for managing authentication and user state
class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  bool _isAuthenticated = false;

  // Getters
  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String get userName => _user?.displayName ?? 'User';
  String get userEmail => _user?.email ?? '';
  int get streakCount => _user?.streakCount ?? 0;

  // Initialize auth state from local storage
  Future<void> initializeAuth() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id');

      if (userId != null) {
        // Restore user from local storage
        _user = UserModel(
          uid: userId,
          displayName: prefs.getString('user_name') ?? 'User',
          email: prefs.getString('user_email') ?? '',
          photoUrl: prefs.getString('user_photo'),
          streakCount: prefs.getInt('streak_count') ?? 0,
        );
        _isAuthenticated = true;
        _updateStreak();
      }
    } catch (e) {
      debugPrint('Error initializing auth: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Sign in with email/password (simulated – uses SharedPreferences)
  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Simulate auth delay
      await Future.delayed(const Duration(milliseconds: 800));

      // Basic validation
      if (email.isEmpty || !email.contains('@')) {
        _isLoading = false;
        notifyListeners();
        return false;
      }
      if (password.length < 6) {
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final prefs = await SharedPreferences.getInstance();
      final storedEmail = prefs.getString('registered_email_$email');
      final storedPassword = prefs.getString('registered_password_$email');

      if (storedEmail == null) {
        // Account not found
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (storedPassword != password) {
        // Wrong password
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final userId = prefs.getString('user_id_for_$email') ?? email.hashCode.toString();

      _user = UserModel(
        uid: userId,
        displayName: prefs.getString('user_name_for_$email') ?? email.split('@')[0],
        email: email,
        streakCount: prefs.getInt('streak_count') ?? 0,
      );
      _isAuthenticated = true;

      await _saveUserToPrefs();
      _updateStreak();
    } catch (e) {
      debugPrint('Sign in error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }

    _isLoading = false;
    notifyListeners();
    return true;
  }

  // Register with email/password
  Future<bool> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 800));

      if (name.isEmpty || email.isEmpty || password.length < 6) {
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final prefs = await SharedPreferences.getInstance();
      final userId = DateTime.now().millisecondsSinceEpoch.toString();

      // Save registration data
      await prefs.setString('registered_email_$email', email);
      await prefs.setString('registered_password_$email', password);
      await prefs.setString('user_id_for_$email', userId);
      await prefs.setString('user_name_for_$email', name);

      _user = UserModel(
        uid: userId,
        displayName: name,
        email: email,
        streakCount: 0,
      );
      _isAuthenticated = true;

      await _saveUserToPrefs();
    } catch (e) {
      debugPrint('Registration error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }

    _isLoading = false;
    notifyListeners();
    return true;
  }

  // Sign in with Google (stub for Firebase integration)
  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 1000));

      // In production, use google_sign_in + firebase_auth
      _user = UserModel(
        uid: 'google_user_${DateTime.now().millisecondsSinceEpoch}',
        displayName: 'Google User',
        email: 'user@gmail.com',
        streakCount: 0,
      );
      _isAuthenticated = true;
      await _saveUserToPrefs();
    } catch (e) {
      debugPrint('Google sign in error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }

    _isLoading = false;
    notifyListeners();
    return true;
  }

  // Sign out
  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_id');
      await prefs.remove('user_name');
      await prefs.remove('user_email');
      await prefs.remove('user_photo');

      _user = null;
      _isAuthenticated = false;
    } catch (e) {
      debugPrint('Sign out error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Update user profile
  Future<void> updateProfile({
    String? displayName,
    String? photoUrl,
    UserSettings? settings,
  }) async {
    if (_user == null) return;

    _user = _user!.copyWith(
      displayName: displayName,
      photoUrl: photoUrl,
      settings: settings,
    );

    await _saveUserToPrefs();
    notifyListeners();
  }

  // Save user data to SharedPreferences
  Future<void> _saveUserToPrefs() async {
    if (_user == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_id', _user!.uid);
    await prefs.setString('user_name', _user!.displayName);
    await prefs.setString('user_email', _user!.email);
    if (_user!.photoUrl != null) {
      await prefs.setString('user_photo', _user!.photoUrl!);
    }
    await prefs.setInt('streak_count', _user!.streakCount);
  }

  // Update streak count based on last activity
  void _updateStreak() {
    if (_user == null) return;

    final now = DateTime.now();
    final lastActive = _user!.lastActiveDate;

    if (lastActive == null) {
      _user = _user!.copyWith(
        streakCount: 1,
        lastActiveDate: now,
      );
    } else {
      final daysSinceLastActive = now.difference(lastActive).inDays;

      if (daysSinceLastActive == 1) {
        // Consecutive day – increment streak
        _user = _user!.copyWith(
          streakCount: _user!.streakCount + 1,
          lastActiveDate: now,
        );
      } else if (daysSinceLastActive > 1) {
        // Streak broken
        _user = _user!.copyWith(streakCount: 1, lastActiveDate: now);
      }
    }

    _saveUserToPrefs();
  }
}
