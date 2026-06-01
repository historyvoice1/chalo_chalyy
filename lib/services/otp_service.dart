import 'dart:math';
import 'package:chalo_chaly/database/database_helper.dart';
import 'package:chalo_chaly/models/otp_model.dart';
import 'package:uuid/uuid.dart';

class OTPService {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  static const uuid = Uuid();
  static const int otpExpiryMinutes = 5;
  static const int maxOTPRequestsPerHour = 3;

  // Generate and send OTP
  Future<Map<String, dynamic>> generateOTP({
    required String mobileNumber,
    String purpose = OTPPurposes.passwordReset,
  }) async {
    try {
      // Check rate limiting
      final recentOTPs = await _databaseHelper.getRecentOTPsByMobile(
        mobileNumber,
        DateTime.now().subtract(const Duration(hours: 1)),
      );

      if (recentOTPs.length >= maxOTPRequestsPerHour) {
        return {
          'success': false,
          'message': 'Too many OTP requests. Please try again later.',
        };
      }

      // Generate 6-digit OTP
      final otpCode = _generateOTPCode();

      // Create OTP record
      final otp = OTP(
        id: uuid.v4(),
        mobileNumber: mobileNumber,
        otpCode: otpCode,
        createdAt: DateTime.now(),
        expiresAt: DateTime.now().add(Duration(minutes: otpExpiryMinutes)),
        isVerified: false,
        purpose: purpose,
      );

      // Save to database
      await _databaseHelper.insertOTP(otp);

      // TODO: Send OTP via SMS gateway
      // For development, return OTP in response
      print('OTP for $mobileNumber: $otpCode');

      return {
        'success': true,
        'message': 'OTP sent successfully',
        'otp_code': otpCode, // Remove in production
        'expires_in': otpExpiryMinutes,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to generate OTP: ${e.toString()}',
      };
    }
  }

  // Verify OTP
  Future<Map<String, dynamic>> verifyOTP({
    required String mobileNumber,
    required String otpCode,
    String purpose = OTPPurposes.passwordReset,
  }) async {
    try {
      // Get latest OTP for this mobile number
      final otp = await _databaseHelper.getLatestOTPByMobile(
        mobileNumber,
        purpose,
      );

      if (otp == null) {
        return {
          'success': false,
          'message': 'No OTP found for this mobile number',
        };
      }

      // Check if already verified
      if (otp.isVerified) {
        return {
          'success': false,
          'message': 'OTP already used',
        };
      }

      // Check if expired
      if (otp.isExpired) {
        return {
          'success': false,
          'message': 'OTP has expired. Please request a new one.',
        };
      }

      // Verify OTP code
      if (otp.otpCode != otpCode) {
        return {
          'success': false,
          'message': 'Invalid OTP code',
        };
      }

      // Mark as verified
      final updatedOTP = otp.copyWith(isVerified: true);
      await _databaseHelper.updateOTP(updatedOTP);

      return {
        'success': true,
        'message': 'OTP verified successfully',
        'otp_id': otp.id,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to verify OTP: ${e.toString()}',
      };
    }
  }

  // Resend OTP
  Future<Map<String, dynamic>> resendOTP({
    required String mobileNumber,
    String purpose = OTPPurposes.passwordReset,
  }) async {
    try {
      // Invalidate previous OTPs
      await _databaseHelper.invalidateOTPsByMobile(mobileNumber, purpose);

      // Generate new OTP
      return await generateOTP(
        mobileNumber: mobileNumber,
        purpose: purpose,
      );
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to resend OTP: ${e.toString()}',
      };
    }
  }

  // Generate random 6-digit OTP
  String _generateOTPCode() {
    final random = Random();
    final code = random.nextInt(900000) + 100000; // 100000 to 999999
    return code.toString();
  }

  // Clean up expired OTPs (run periodically)
  Future<void> cleanupExpiredOTPs() async {
    try {
      await _databaseHelper.deleteExpiredOTPs();
    } catch (e) {
      print('Error cleaning up expired OTPs: $e');
    }
  }

  // Check if mobile number can request OTP
  Future<bool> canRequestOTP(String mobileNumber) async {
    try {
      final recentOTPs = await _databaseHelper.getRecentOTPsByMobile(
        mobileNumber,
        DateTime.now().subtract(const Duration(hours: 1)),
      );
      return recentOTPs.length < maxOTPRequestsPerHour;
    } catch (e) {
      return false;
    }
  }

  // Get remaining OTP requests
  Future<int> getRemainingOTPRequests(String mobileNumber) async {
    try {
      final recentOTPs = await _databaseHelper.getRecentOTPsByMobile(
        mobileNumber,
        DateTime.now().subtract(const Duration(hours: 1)),
      );
      return maxOTPRequestsPerHour - recentOTPs.length;
    } catch (e) {
      return 0;
    }
  }
}
