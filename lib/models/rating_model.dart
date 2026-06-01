class Rating {
  final String? id;
  final String reviewerId;
  final String reviewedUserId;
  final String bookingId;
  final int rating; // 1-5
  final String? review;
  final DateTime? createdAt;
  final String? reviewerName;
  final String? reviewedUserName;

  Rating({
    this.id,
    required this.reviewerId,
    required this.reviewedUserId,
    required this.bookingId,
    required this.rating,
    this.review,
    this.createdAt,
    this.reviewerName,
    this.reviewedUserName,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reviewer_id': reviewerId,
      'reviewed_user_id': reviewedUserId,
      'booking_id': bookingId,
      'rating': rating,
      'review': review,
      'created_at': createdAt?.toIso8601String(),
      'reviewer_name': reviewerName,
      'reviewed_user_name': reviewedUserName,
    };
  }

  // Create from JSON
  factory Rating.fromJson(Map<String, dynamic> json) {
    return Rating(
      id: json['id'] as String?,
      reviewerId: json['reviewer_id'] as String? ?? '',
      reviewedUserId: json['reviewed_user_id'] as String? ?? '',
      bookingId: json['booking_id'] as String? ?? '',
      rating: json['rating'] as int? ?? 0,
      review: json['review'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      reviewerName: json['reviewer_name'] as String?,
      reviewedUserName: json['reviewed_user_name'] as String?,
    );
  }

  // Copy with modifications
  Rating copyWith({
    String? id,
    String? reviewerId,
    String? reviewedUserId,
    String? bookingId,
    int? rating,
    String? review,
    DateTime? createdAt,
    String? reviewerName,
    String? reviewedUserName,
  }) {
    return Rating(
      id: id ?? this.id,
      reviewerId: reviewerId ?? this.reviewerId,
      reviewedUserId: reviewedUserId ?? this.reviewedUserId,
      bookingId: bookingId ?? this.bookingId,
      rating: rating ?? this.rating,
      review: review ?? this.review,
      createdAt: createdAt ?? this.createdAt,
      reviewerName: reviewerName ?? this.reviewerName,
      reviewedUserName: reviewedUserName ?? this.reviewedUserName,
    );
  }

  @override
  String toString() {
    return 'Rating(id: $id, rating: $rating, reviewer: $reviewerId)';
  }
}

// Rating Statistics
class RatingStatistics {
  final String userId;
  final double averageRating;
  final int totalRatings;
  final int fiveStars;
  final int fourStars;
  final int threeStars;
  final int twoStars;
  final int oneStar;

  RatingStatistics({
    required this.userId,
    required this.averageRating,
    required this.totalRatings,
    this.fiveStars = 0,
    this.fourStars = 0,
    this.threeStars = 0,
    this.twoStars = 0,
    this.oneStar = 0,
  });

  factory RatingStatistics.fromJson(Map<String, dynamic> json) {
    return RatingStatistics(
      userId: json['user_id'] as String? ?? '',
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0.0,
      totalRatings: json['total_ratings'] as int? ?? 0,
      fiveStars: json['five_stars'] as int? ?? 0,
      fourStars: json['four_stars'] as int? ?? 0,
      threeStars: json['three_stars'] as int? ?? 0,
      twoStars: json['two_stars'] as int? ?? 0,
      oneStar: json['one_star'] as int? ?? 0,
    );
  }

  String get ratingBadge {
    if (averageRating >= 4.5) return 'Excellent';
    if (averageRating >= 4.0) return 'Very Good';
    if (averageRating >= 3.5) return 'Good';
    if (averageRating >= 3.0) return 'Average';
    return 'Below Average';
  }

  bool get isTopRated => averageRating >= 4.5 && totalRatings >= 10;
}
