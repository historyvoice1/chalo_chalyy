import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:chalo_chaly/models/user_model.dart';
import 'package:chalo_chaly/services/auth_service.dart';
import 'package:chalo_chaly/constants/app_constants.dart';
import 'package:chalo_chaly/services/fcm_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final FCMService _fcmService = FCMService();
  late SharedPreferences _prefs;

  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isLoggedIn = false;

  // Getters
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _isLoggedIn;
  bool get isDriver => _currentUser?.userType == AppConstants.userTypeDriver;
  bool get isPassenger =>
      _currentUser?.userType == AppConstants.userTypePassenger;

  // Initialize SharedPreferences
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _checkLoginStatus();
  }

  // Check if user is already logged in
  Future<void> _checkLoginStatus() async {
    final isLoggedIn = _prefs.getBool(AppConstants.spIsLoggedIn) ?? false;
    if (isLoggedIn) {
      final userId = _prefs.getString(AppConstants.spUserId);
      if (userId != null) {
        _currentUser = await _authService.getUserById(userId);
        _isLoggedIn = _currentUser != null;
        if (_isLoggedIn && _currentUser?.id != null) {
          await _fcmService.initialize(_currentUser!.id);
        }
      }
    }
    notifyListeners();
  }

  // Register new user
  Future<bool> register({
    required String fullName,
    required String mobileNumber,
    required String password,
    required String userType,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.register(
        fullName: fullName,
        mobileNumber: mobileNumber,
        password: password,
        userType: userType,
      );

      if (result['success']) {
        _currentUser = result['user'];
        _isLoggedIn = true;

        // Save to SharedPreferences
        await _saveUserToPreferences(_currentUser!);

        // Initialize FCM push notifications
        if (_currentUser?.id != null) {
          await _fcmService.initialize(_currentUser!.id);
        }

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Registration failed: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    } finally {
      // Ensure loading is always set to false
      _isLoading = false;
      notifyListeners();
    }
  }

  // Login user
  Future<bool> login({
    required String mobileNumber,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.login(
        mobileNumber: mobileNumber,
        password: password,
      );

      if (result['success']) {
        _currentUser = result['user'];
        _isLoggedIn = true;

        // Save to SharedPreferences
        await _saveUserToPreferences(_currentUser!);

        // Initialize FCM push notifications
        if (_currentUser?.id != null) {
          await _fcmService.initialize(_currentUser!.id);
        }

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Login failed: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    } finally {
      // Ensure loading is always set to false
      _isLoading = false;
      notifyListeners();
    }
  }

  // Logout user
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Unregister FCM token from Firestore
      if (_currentUser?.id != null) {
        await _fcmService.removeTokenFromFirestore(_currentUser!.id!);
      }

      await _authService.logout();
      _currentUser = null;
      _isLoggedIn = false;

      // Clear SharedPreferences
      await _prefs.remove(AppConstants.spUserToken);
      await _prefs.remove(AppConstants.spUserId);
      await _prefs.remove(AppConstants.spUserType);
      await _prefs.remove(AppConstants.spUserName);
      await _prefs.remove(AppConstants.spUserMobile);
      await _prefs.setBool(AppConstants.spIsLoggedIn, false);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Logout failed: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update user profile
  Future<bool> updateProfile(User user) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.updateUserProfile(user);

      if (result['success']) {
        _currentUser = result['user'];
        await _saveUserToPreferences(_currentUser!);

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Update failed: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Change password
  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    if (_currentUser == null) {
      _errorMessage = 'No user logged in';
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.changePassword(
        userId: _currentUser!.id!,
        oldPassword: oldPassword,
        newPassword: newPassword,
      );

      if (result['success']) {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Change password failed: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Save user to SharedPreferences
  Future<void> _saveUserToPreferences(User user) async {
    await _prefs.setString(AppConstants.spUserId, user.id ?? '');
    await _prefs.setString(AppConstants.spUserType, user.userType);
    await _prefs.setString(AppConstants.spUserName, user.fullName);
    await _prefs.setString(AppConstants.spUserMobile, user.mobileNumber);
    await _prefs.setBool(AppConstants.spIsLoggedIn, true);
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
