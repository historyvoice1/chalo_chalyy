import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:chalo_chaly/models/user_model.dart';
import 'package:chalo_chaly/services/firestore_service.dart';
import 'package:chalo_chaly/utils/validators.dart';

class FirebaseAuthService {
  final fb_auth.FirebaseAuth _firebaseAuth = fb_auth.FirebaseAuth.instance;
  final FirestoreService _firestoreService = FirestoreService();

  // Convert mobile number to a dummy email for Firebase Auth
  String mobileToEmail(String mobileNumber) {
    final formatted = Validators.formatMobileNumber(mobileNumber);
    final clean = formatted.replaceAll(RegExp(r'\D'), '');
    return '$clean@chalochaly.com';
  }

  // Register a user with Firebase Auth + Firestore
  Future<Map<String, dynamic>> register({
    required String fullName,
    required String mobileNumber,
    required String password,
    required String userType,
  }) async {
    try {
      final email = mobileToEmail(mobileNumber);
      
      // Create user in Firebase Auth
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final firebaseUser = userCredential.user;
      if (firebaseUser == null) {
        return {
          'success': false,
          'message': 'Failed to create user in Firebase Auth',
        };
      }

      // Update display name in Firebase Auth
      await firebaseUser.updateDisplayName(fullName);

      // Create new user model
      final newUser = User(
        id: firebaseUser.uid, // Use Firebase UID as the user ID!
        fullName: fullName.trim(),
        mobileNumber: Validators.formatMobileNumber(mobileNumber),
        password: password, // Store for local database (hashed in production)
        userType: userType,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isActive: true,
        rating: 5.0,
        totalRides: 0,
        verificationStatus: 'pending',
        isDeactivated: false,
      );

      // Save user to Firestore (fire and forget - don't block UI)
      _firestoreService.saveUser(newUser).catchError((error) {
        print('Firestore save error (non-blocking): $error');
        return null; // Continue anyway
      });

      return {
        'success': true,
        'message': 'Registration successful',
        'user': newUser,
      };
    } on fb_auth.FirebaseAuthException catch (e) {
      String message = 'Registration failed';
      if (e.code == 'email-already-in-use') {
        message = 'This mobile number is already registered';
      } else if (e.code == 'weak-password') {
        message = 'The password provided is too weak';
      } else {
        message = e.message ?? message;
      }
      return {
        'success': false,
        'message': message,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Registration failed: ${e.toString()}',
      };
    }
  }

  // Login a user with Firebase Auth
  Future<Map<String, dynamic>> login({
    required String mobileNumber,
    required String password,
  }) async {
    try {
      final email = mobileToEmail(mobileNumber);
      
      // Sign in with Firebase Auth
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final firebaseUser = userCredential.user;
      if (firebaseUser == null) {
        return {
          'success': false,
          'message': 'Failed to sign in',
        };
      }

      // Fetch user data from Firestore
      final user = await _firestoreService.getUser(firebaseUser.uid);
      if (user == null) {
        return {
          'success': false,
          'message': 'User data not found in database',
        };
      }

      if (!user.isActive) {
        await _firebaseAuth.signOut();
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
    } on fb_auth.FirebaseAuthException catch (e) {
      String message = 'Invalid mobile number or password';
      if (e.code == 'user-not-found') {
        message = 'Mobile number not found';
      } else if (e.code == 'wrong-password') {
        message = 'Invalid password';
      } else if (e.code == 'invalid-credential') {
        message = 'Invalid credentials';
      } else {
        message = e.message ?? message;
      }
      return {
        'success': false,
        'message': message,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Login failed: ${e.toString()}',
      };
    }
  }

  // Change password in Firebase Auth
  Future<Map<String, dynamic>> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return {
          'success': false,
          'message': 'No user currently logged in',
        };
      }

      // Reauthenticate user
      final email = user.email!;
      final credential = fb_auth.EmailAuthProvider.credential(
        email: email,
        password: oldPassword,
      );

      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);

      return {
        'success': true,
        'message': 'Password updated successfully',
      };
    } on fb_auth.FirebaseAuthException catch (e) {
      return {
        'success': false,
        'message': e.message ?? 'Password change failed',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Password change failed: ${e.toString()}',
      };
    }
  }

  // Logout
  Future<void> logout() async {
    await _firebaseAuth.signOut();
  }

  // Get current user ID
  String? get currentUserId => _firebaseAuth.currentUser?.uid;
}
