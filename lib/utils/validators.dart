import 'package:chalo_chaly/constants/app_constants.dart';
import 'package:chalo_chaly/constants/app_strings.dart';

class Validators {
  // Validate Full Name
  static String? validateFullName(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    if (value.length < AppConstants.minNameLength) {
      return AppStrings.invalidFullName;
    }
    if (value.length > AppConstants.maxNameLength) {
      return AppStrings.invalidFullName;
    }
    // Check if name contains only letters and spaces
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value)) {
      return AppStrings.invalidFullName;
    }
    return null;
  }

  // Validate Mobile Number (Pakistan format)
  static String? validateMobileNumber(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    
    // Remove spaces and dashes
    final cleanedValue = value.replaceAll(RegExp(r'[\s\-]'), '');
    
    // Pakistan mobile number patterns:
    // +923001234567, 03001234567, 923001234567
    final mobilePattern = RegExp(r'^(\+92|0)?[0-9]{10}$');
    
    if (!mobilePattern.hasMatch(cleanedValue)) {
      return AppStrings.invalidMobileNumber;
    }
    return null;
  }

  // Validate Password
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    if (value.length < AppConstants.minPasswordLength) {
      return AppStrings.passwordTooShort;
    }
    if (value.length > AppConstants.maxPasswordLength) {
      return 'Password is too long';
    }
    return null;
  }

  // Validate Confirm Password
  static String? validateConfirmPassword(String? value, String? password) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    if (value != password) {
      return AppStrings.passwordMismatch;
    }
    return null;
  }

  // Validate User Type
  static String? validateUserType(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.userTypeRequired;
    }
    return null;
  }

  // Validate Email (optional for future use)
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    final emailPattern = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailPattern.hasMatch(value)) {
      return AppStrings.invalidEmail;
    }
    return null;
  }

  // Format mobile number to standard format
  static String formatMobileNumber(String mobileNumber) {
    final cleaned = mobileNumber.replaceAll(RegExp(r'[\s\-]'), '');
    
    // Convert to standard format: 03001234567
    if (cleaned.startsWith('+92')) {
      return '0' + cleaned.substring(3);
    } else if (cleaned.startsWith('92')) {
      return '0' + cleaned.substring(2);
    }
    return cleaned;
  }

  // Validate all registration fields
  static Map<String, String?> validateRegistration({
    required String fullName,
    required String mobileNumber,
    required String password,
    required String confirmPassword,
    required String userType,
  }) {
    return {
      'fullName': validateFullName(fullName),
      'mobileNumber': validateMobileNumber(mobileNumber),
      'password': validatePassword(password),
      'confirmPassword': validateConfirmPassword(confirmPassword, password),
      'userType': validateUserType(userType),
    };
  }

  // Validate all login fields
  static Map<String, String?> validateLogin({
    required String mobileNumber,
    required String password,
  }) {
    return {
      'mobileNumber': validateMobileNumber(mobileNumber),
      'password': validatePassword(password),
    };
  }
}
