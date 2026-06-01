class OTP {
  final String? id;
  final String mobileNumber;
  final String otpCode;
  final DateTime? createdAt;
  final DateTime? expiresAt;
  final bool isVerified;
  final String purpose; // 'password_reset', 'registration', 'verification'

  OTP({
    this.id,
    required this.mobileNumber,
    required this.otpCode,
    this.createdAt,
    this.expiresAt,
    this.isVerified = false,
    this.purpose = 'password_reset',
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mobile_number': mobileNumber,
      'otp_code': otpCode,
      'created_at': createdAt?.toIso8601String(),
      'expires_at': expiresAt?.toIso8601String(),
      'is_verified': isVerified ? 1 : 0,
      'purpose': purpose,
    };
  }

  // Create from JSON
  factory OTP.fromJson(Map<String, dynamic> json) {
    return OTP(
      id: json['id'] as String?,
      mobileNumber: json['mobile_number'] as String? ?? '',
      otpCode: json['otp_code'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      expiresAt: json['expires_at'] != null
          ? DateTime.parse(json['expires_at'] as String)
          : null,
      isVerified: (json['is_verified'] as int?) == 1,
      purpose: json['purpose'] as String? ?? 'password_reset',
    );
  }

  // Copy with modifications
  OTP copyWith({
    String? id,
    String? mobileNumber,
    String? otpCode,
    DateTime? createdAt,
    DateTime? expiresAt,
    bool? isVerified,
    String? purpose,
  }) {
    return OTP(
      id: id ?? this.id,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      otpCode: otpCode ?? this.otpCode,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      isVerified: isVerified ?? this.isVerified,
      purpose: purpose ?? this.purpose,
    );
  }

  bool get isExpired {
    if (expiresAt == null) return true;
    return DateTime.now().isAfter(expiresAt!);
  }

  bool get isValid => !isExpired && !isVerified;

  @override
  String toString() {
    return 'OTP(mobile: $mobileNumber, code: $otpCode, expired: $isExpired)';
  }
}

// OTP purposes
class OTPPurposes {
  static const String passwordReset = 'password_reset';
  static const String registration = 'registration';
  static const String verification = 'verification';
}
