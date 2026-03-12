import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

/// Manages authentication state: OTP login, session persistence
class AuthProvider extends ChangeNotifier {
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyUserId = 'user_id';
  static const String _keyUserJson = 'user_json';
  static const String _keyIsOnboarded = 'is_onboarded';

  UserModel? _currentUser;
  bool _isLoggedIn = false;
  bool _isOnboarded = false;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _error;

  AuthProvider() {
    initialize();
  }

  // OTP flow state
  String? _pendingMobile;
  bool _otpSent = false;
  int _otpResendSeconds = 60;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;
  bool get isOnboarded => _isOnboarded;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get pendingMobile => _pendingMobile;
  bool get otpSent => _otpSent;
  int get otpResendSeconds => _otpResendSeconds;
  bool get isInitialized => _isInitialized;

  /// Initialize auth state from persistent storage on app startup
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      _isOnboarded = prefs.getBool(_keyIsOnboarded) ?? false;
      _isLoggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;

      if (_isLoggedIn) {
        final userJson = prefs.getString(_keyUserJson);
        if (userJson != null) {
          _currentUser = UserModel.fromJson(jsonDecode(userJson));
        }
      }
    } catch (e) {
      debugPrint('AuthProvider.initialize error: $e');
      _isLoggedIn = false;
    } finally {
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    }
  }

  /// Mark onboarding as complete
  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsOnboarded, true);
    _isOnboarded = true;
    notifyListeners();
  }

  /// Send OTP to the provided mobile number
  /// In production: calls backend / Firebase Auth
  Future<bool> sendOtp(String mobile) async {
    _setLoading(true);
    _clearError();

    try {
      // Simulate network call (replace with real API in production)
      await Future.delayed(const Duration(seconds: 2));

      if (mobile.length != 10) {
        _setError('Please enter a valid 10-digit mobile number');
        return false;
      }

      _pendingMobile = mobile;
      _otpSent = true;
      _startOtpTimer();
      return true;
    } catch (e) {
      _setError('Failed to send OTP. Please check your connection.');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Verify OTP — in production, validates against backend/Firebase
  Future<bool> verifyOtp(String otp) async {
    _setLoading(true);
    _clearError();

    try {
      await Future.delayed(const Duration(seconds: 1));

      // Demo: accept any 6-digit OTP; replace with real validation
      if (otp.length != 6) {
        _setError('Invalid OTP. Please enter 6 digits.');
        return false;
      }

      // Create or fetch user profile
      final user = UserModel(
        id: 'user-${DateTime.now().millisecondsSinceEpoch}',
        name: 'Patient',
        mobile: _pendingMobile ?? '',
        language: 'en',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _persistSession(user);
      return true;
    } catch (e) {
      _setError('Verification failed. Try again.');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Update user profile
  Future<void> updateProfile(UserModel updatedUser) async {
    _currentUser = updatedUser;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserJson, jsonEncode(updatedUser.toJson()));
    notifyListeners();
  }

  /// Logout and clear session
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyIsLoggedIn);
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyUserJson);
    _currentUser = null;
    _isLoggedIn = false;
    _otpSent = false;
    _pendingMobile = null;
    notifyListeners();
  }

  /// ── PRIVATE HELPERS ──────────────────────────────────────────
  Future<void> _persistSession(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, true);
    await prefs.setString(_keyUserId, user.id);
    await prefs.setString(_keyUserJson, jsonEncode(user.toJson()));
    _currentUser = user;
    _isLoggedIn = true;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String msg) {
    _error = msg;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }

  void _startOtpTimer() {
    _otpResendSeconds = 60;
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      _otpResendSeconds--;
      notifyListeners();
      return _otpResendSeconds > 0;
    });
  }
}
