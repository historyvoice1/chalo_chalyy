import 'package:intl/intl.dart';

class User {
  final String? id;
  final String fullName;
  final String mobileNumber;
  final String password;
  final String userType; // 'driver', 'passenger', 'admin', 'super_admin'
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isActive;
  final String? profileImage;
  final double? rating;
  final int? totalRides;
  final String? verificationStatus; // 'pending', 'verified', 'rejected'
  final bool isDeactivated;

  User({
    this.id,
    required this.fullName,
    required this.mobileNumber,
    required this.password,
    required this.userType,
    this.createdAt,
    this.updatedAt,
    this.isActive = true,
    this.profileImage,
    this.rating,
    this.totalRides,
    this.verificationStatus,
    this.isDeactivated = false,
  });

  // Convert User to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'mobile_number': mobileNumber,
      'password': password,
      'user_type': userType,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'is_active': isActive ? 1 : 0,
      'profile_image': profileImage,
      'rating': rating,
      'total_rides': totalRides,
      'verification_status': verificationStatus,
      'is_deactivated': isDeactivated ? 1 : 0,
    };
  }

  // Create User from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String?,
      fullName: json['full_name'] as String? ?? '',
      mobileNumber: json['mobile_number'] as String? ?? '',
      password: json['password'] as String? ?? '',
      userType: json['user_type'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      isActive: (json['is_active'] as int? ?? 1) == 1,
      profileImage: json['profile_image'] as String?,
      rating: (json['rating'] as num?)?.toDouble(),
      totalRides: json['total_rides'] as int?,
      verificationStatus: json['verification_status'] as String?,
      isDeactivated: (json['is_deactivated'] as int? ?? 0) == 1,
    );
  }

  // Create a copy with modifications
  User copyWith({
    String? id,
    String? fullName,
    String? mobileNumber,
    String? password,
    String? userType,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
    String? profileImage,
    double? rating,
    int? totalRides,
    String? verificationStatus,
    bool? isDeactivated,
  }) {
    return User(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      password: password ?? this.password,
      userType: userType ?? this.userType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      profileImage: profileImage ?? this.profileImage,
      rating: rating ?? this.rating,
      totalRides: totalRides ?? this.totalRides,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      isDeactivated: isDeactivated ?? this.isDeactivated,
    );
  }

  // Helper getters
  bool get isDriver => userType == 'driver';
  bool get isPassenger => userType == 'passenger';
  bool get isAdmin => userType == 'admin';
  bool get isSuperAdmin => userType == 'super_admin';
  bool get isVerified => verificationStatus == 'verified';
  bool get isVerificationPending => verificationStatus == 'pending';
  bool get isVerificationRejected => verificationStatus == 'rejected';

  @override
  String toString() {
    return 'User(id: $id, fullName: $fullName, mobileNumber: $mobileNumber, userType: $userType)';
  }
}
