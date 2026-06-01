import 'package:chalo_chaly/database/database_helper.dart';
import 'package:chalo_chaly/models/user_model.dart';
import 'package:chalo_chaly/utils/validators.dart';
import 'package:uuid/uuid.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class AuthService {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  static const uuid = Uuid();

  // Register a new user
  Future<Map<String, dynamic>> register({
    required String fullName,
    required String mobileNumber,
    required String password,
    required String userType,
  }) async {
    try {
      // Validate inputs
      final validationErrors = Validators.validateRegistration(
        fullName: fullName,
        mobileNumber: mobileNumber,
        password: password,
        confirmPassword: password,
        userType: userType,
      );

      // Check for validation errors
      final errors = validationErrors.values.where((e) => e != null).toList();
      if (errors.isNotEmpty) {
        return {
          'success': false,
          'message': errors.first,
          'errors': validationErrors,
        };
      }

      // Format mobile number
      final formattedMobile = Validators.formatMobileNumber(mobileNumber);

      // Check if mobile number already exists
      final existingUser =
          await _databaseHelper.getUserByMobileNumber(formattedMobile);
      if (existingUser != null) {
        return {
          'success': false,
          'message': 'This mobile number is already registered',
          'errors': {'mobileNumber': 'Mobile number already exists'},
        };
      }

      // Hash password
      final hashedPassword = _hashPassword(password);

      // Create new user
      final newUser = User(
        id: uuid.v4(),
        fullName: fullName.trim(),
        mobileNumber: formattedMobile,
        password: hashedPassword,
        userType: userType,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isActive: true,
      );

      // Insert user into database
      await _databaseHelper.insertUser(newUser);

      return {
        'success': true,
        'message': 'Registration successful',
        'user': newUser,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Registration failed: ${e.toString()}',
      };
    }
  }

  // Login user
  Future<Map<String, dynamic>> login({
    required String mobileNumber,
    required String password,
  }) async {
    try {
      // Validate inputs
      final validationErrors = Validators.validateLogin(
        mobileNumber: mobileNumber,
        password: password,
      );

      // Check for validation errors
      final errors = validationErrors.values.where((e) => e != null).toList();
      if (errors.isNotEmpty) {
        return {
          'success': false,
          'message': errors.first,
          'errors': validationErrors,
        };
      }

      // Format mobile number
      final formattedMobile = Validators.formatMobileNumber(mobileNumber);

      // Get user from database
      final user = await _databaseHelper.getUserByMobileNumber(formattedMobile);

      if (user == null) {
        return {
          'success': false,
          'message': 'Mobile number not found',
          'errors': {'mobileNumber': 'User not found'},
        };
      }

      // Verify password
      final hashedPassword = _hashPassword(password);
      if (user.password != hashedPassword) {
        return {
          'success': false,
          'message': 'Invalid password',
          'errors': {'password': 'Incorrect password'},
        };
      }

      // Check if user is active
      if (!user.isActive) {
        return {
          'success': false,
          'message': 'Account is inactive',
        };
      }

      return {
        'success': true,
        'message': 'Login successful',
        'user': user,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Login failed: ${e.toString()}',
      };
    }
  }

  // Hash password using SHA256
  String _hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  // Verify password
  bool _verifyPassword(String password, String hash) {
    return _hashPassword(password) == hash;
  }

  // Get user by ID
  Future<User?> getUserById(String id) async {
    try {
      return await _databaseHelper.getUserById(id);
    } catch (e) {
      return null;
    }
  }

  // Get user by mobile number
  Future<User?> getUserByMobileNumber(String mobileNumber) async {
    try {
      final formattedMobile = Validators.formatMobileNumber(mobileNumber);
      return await _databaseHelper.getUserByMobileNumber(formattedMobile);
    } catch (e) {
      return null;
    }
  }

  // Update user profile
  Future<Map<String, dynamic>> updateUserProfile(User user) async {
    try {
      await _databaseHelper.updateUser(user);
      return {
        'success': true,
        'message': 'Profile updated successfully',
        'user': user,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to update profile: ${e.toString()}',
      };
    }
  }

  // Change password
  Future<Map<String, dynamic>> changePassword({
    required String userId,
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      final user = await _databaseHelper.getUserById(userId);
      if (user == null) {
        return {
          'success': false,
          'message': 'User not found',
        };
      }

      // Verify old password
      if (user.password != _hashPassword(oldPassword)) {
        return {
          'success': false,
          'message': 'Old password is incorrect',
        };
      }

      // Validate new password
      final validationError = Validators.validatePassword(newPassword);
      if (validationError != null) {
        return {
          'success': false,
          'message': validationError,
        };
      }

      // Update password
      final updatedUser = user.copyWith(
        password: _hashPassword(newPassword),
        updatedAt: DateTime.now(),
      );

      await _databaseHelper.updateUser(updatedUser);

      return {
        'success': true,
        'message': 'Password changed successfully',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to change password: ${e.toString()}',
      };
    }
  }

  // Logout (clear local data if needed)
  Future<void> logout() async {
    try {
      // Clear any cached data if needed
      // This is where you'd clear SharedPreferences, tokens, etc.
    } catch (e) {
      // Handle logout error
    }
  }
}
