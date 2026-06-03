import 'package:chalo_chaly/database/database_helper.dart';
import 'package:chalo_chaly/models/user_model.dart';
import 'package:chalo_chaly/services/firebase_auth_service.dart';
import 'package:chalo_chaly/services/firestore_service.dart';
import 'package:chalo_chaly/utils/validators.dart';

class AuthService {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final FirebaseAuthService _firebaseAuthService = FirebaseAuthService();
  final FirestoreService _firestoreService = FirestoreService();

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

      // Call Firebase Auth to register user
      final result = await _firebaseAuthService.register(
        fullName: fullName,
        mobileNumber: formattedMobile,
        password: password,
        userType: userType,
      );

      if (result['success']) {
        final User newUser = result['user'];
        
        // Save to local SQLite database as cache
        try {
          await _databaseHelper.insertUser(newUser);
        } catch (dbError) {
          // Log database error but continue (Firebase account created successfully)
          print('Local database error: $dbError');
          // Still return success since Firebase account was created
        }

        return {
          'success': true,
          'message': 'Registration successful',
          'user': newUser,
        };
      } else {
        return result;
      }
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

      // Call Firebase Auth to login
      final result = await _firebaseAuthService.login(
        mobileNumber: mobileNumber,
        password: password,
      );

      if (result['success']) {
        final User user = result['user'];

        // Save to local SQLite database as cache
        try {
          await _databaseHelper.insertUser(user);
        } catch (dbError) {
          // Log database error but continue (Firebase login successful)
          print('Local database error: $dbError');
          // Still return success since Firebase login was successful
        }

        return {
          'success': true,
          'message': 'Login successful',
          'user': user,
        };
      } else {
        return result;
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Login failed: ${e.toString()}',
      };
    }
  }

  // Get user by ID (try Firestore first, fallback/sync to SQLite)
  Future<User?> getUserById(String id) async {
    try {
      // Get from Firestore
      final user = await _firestoreService.getUser(id);
      if (user != null) {
        // Sync local cache
        await _databaseHelper.insertUser(user);
        return user;
      }
      // Fallback to SQLite
      return await _databaseHelper.getUserById(id);
    } catch (e) {
      return await _databaseHelper.getUserById(id);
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

  // Update user profile in both Firestore and local cache
  Future<Map<String, dynamic>> updateUserProfile(User user) async {
    try {
      if (user.id == null) {
        return {
          'success': false,
          'message': 'User ID is missing',
        };
      }

      // Update in Firestore
      await _firestoreService.saveUser(user);

      // Update in local SQLite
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
      // Validate new password
      final validationError = Validators.validatePassword(newPassword);
      if (validationError != null) {
        return {
          'success': false,
          'message': validationError,
        };
      }

      // Change in Firebase Auth
      final result = await _firebaseAuthService.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
      );

      return result;
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to change password: ${e.toString()}',
      };
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _firebaseAuthService.logout();
    } catch (e) {
      // Handle logout error
    }
  }
}
