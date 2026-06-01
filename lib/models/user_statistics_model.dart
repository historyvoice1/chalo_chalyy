class UserStatistics {
  final String? id;
  final String userId;
  final int activePosts;
  final int completedTrips;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final double? averageRating;
  final int? totalEarnings;

  UserStatistics({
    this.id,
    required this.userId,
    this.activePosts = 0,
    this.completedTrips = 0,
    this.createdAt,
    this.updatedAt,
    this.averageRating,
    this.totalEarnings,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'active_posts': activePosts,
      'completed_trips': completedTrips,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'average_rating': averageRating,
      'total_earnings': totalEarnings,
    };
  }

  // Create from JSON
  factory UserStatistics.fromJson(Map<String, dynamic> json) {
    return UserStatistics(
      id: json['id'] as String?,
      userId: json['user_id'] as String? ?? '',
      activePosts: json['active_posts'] as int? ?? 0,
      completedTrips: json['completed_trips'] as int? ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      averageRating: (json['average_rating'] as num?)?.toDouble(),
      totalEarnings: json['total_earnings'] as int?,
    );
  }

  // Copy with modifications
  UserStatistics copyWith({
    String? id,
    String? userId,
    int? activePosts,
    int? completedTrips,
    DateTime? createdAt,
    DateTime? updatedAt,
    double? averageRating,
    int? totalEarnings,
  }) {
    return UserStatistics(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      activePosts: activePosts ?? this.activePosts,
      completedTrips: completedTrips ?? this.completedTrips,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      averageRating: averageRating ?? this.averageRating,
      totalEarnings: totalEarnings ?? this.totalEarnings,
    );
  }

  @override
  String toString() {
    return 'UserStatistics(userId: $userId, activePosts: $activePosts, completedTrips: $completedTrips)';
  }
}
