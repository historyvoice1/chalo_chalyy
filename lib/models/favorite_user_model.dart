class FavoriteUser {
  final String? id;
  final String userId;
  final String favoriteUserId;
  final DateTime? createdAt;
  final String? favoriteUserName;
  final String? favoriteUserMobile;
  final String? favoriteUserType;
  final double? favoriteUserRating;
  final String? favoriteUserPhoto;

  FavoriteUser({
    this.id,
    required this.userId,
    required this.favoriteUserId,
    this.createdAt,
    this.favoriteUserName,
    this.favoriteUserMobile,
    this.favoriteUserType,
    this.favoriteUserRating,
    this.favoriteUserPhoto,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'favorite_user_id': favoriteUserId,
      'created_at': createdAt?.toIso8601String(),
      'favorite_user_name': favoriteUserName,
      'favorite_user_mobile': favoriteUserMobile,
      'favorite_user_type': favoriteUserType,
      'favorite_user_rating': favoriteUserRating,
      'favorite_user_photo': favoriteUserPhoto,
    };
  }

  // Create from JSON
  factory FavoriteUser.fromJson(Map<String, dynamic> json) {
    return FavoriteUser(
      id: json['id'] as String?,
      userId: json['user_id'] as String? ?? '',
      favoriteUserId: json['favorite_user_id'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      favoriteUserName: json['favorite_user_name'] as String?,
      favoriteUserMobile: json['favorite_user_mobile'] as String?,
      favoriteUserType: json['favorite_user_type'] as String?,
      favoriteUserRating: (json['favorite_user_rating'] as num?)?.toDouble(),
      favoriteUserPhoto: json['favorite_user_photo'] as String?,
    );
  }

  // Copy with modifications
  FavoriteUser copyWith({
    String? id,
    String? userId,
    String? favoriteUserId,
    DateTime? createdAt,
    String? favoriteUserName,
    String? favoriteUserMobile,
    String? favoriteUserType,
    double? favoriteUserRating,
    String? favoriteUserPhoto,
  }) {
    return FavoriteUser(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      favoriteUserId: favoriteUserId ?? this.favoriteUserId,
      createdAt: createdAt ?? this.createdAt,
      favoriteUserName: favoriteUserName ?? this.favoriteUserName,
      favoriteUserMobile: favoriteUserMobile ?? this.favoriteUserMobile,
      favoriteUserType: favoriteUserType ?? this.favoriteUserType,
      favoriteUserRating: favoriteUserRating ?? this.favoriteUserRating,
      favoriteUserPhoto: favoriteUserPhoto ?? this.favoriteUserPhoto,
    );
  }

  bool get isDriver => favoriteUserType == 'driver';
  bool get isPassenger => favoriteUserType == 'passenger';

  @override
  String toString() {
    return 'FavoriteUser(id: $id, user: $userId, favorite: $favoriteUserId)';
  }
}
