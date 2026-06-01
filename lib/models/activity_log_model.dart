class ActivityLog {
  final String? id;
  final String userId;
  final String actionType;
  final String actionDetails;
  final DateTime? createdAt;
  final String? relatedId;
  final Map<String, dynamic>? metadata;

  ActivityLog({
    this.id,
    required this.userId,
    required this.actionType,
    required this.actionDetails,
    this.createdAt,
    this.relatedId,
    this.metadata,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'action_type': actionType,
      'action_details': actionDetails,
      'created_at': createdAt?.toIso8601String(),
      'related_id': relatedId,
      'metadata': metadata != null ? metadata.toString() : null,
    };
  }

  // Create from JSON
  factory ActivityLog.fromJson(Map<String, dynamic> json) {
    return ActivityLog(
      id: json['id'] as String?,
      userId: json['user_id'] as String? ?? '',
      actionType: json['action_type'] as String? ?? '',
      actionDetails: json['action_details'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      relatedId: json['related_id'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  // Copy with modifications
  ActivityLog copyWith({
    String? id,
    String? userId,
    String? actionType,
    String? actionDetails,
    DateTime? createdAt,
    String? relatedId,
    Map<String, dynamic>? metadata,
  }) {
    return ActivityLog(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      actionType: actionType ?? this.actionType,
      actionDetails: actionDetails ?? this.actionDetails,
      createdAt: createdAt ?? this.createdAt,
      relatedId: relatedId ?? this.relatedId,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  String toString() {
    return 'ActivityLog(id: $id, user: $userId, action: $actionType)';
  }
}

// Activity Types
class ActivityTypes {
  static const String ridePosted = 'ride_posted';
  static const String rideCancelled = 'ride_cancelled';
  static const String rideCompleted = 'ride_completed';
  static const String bookingCreated = 'booking_created';
  static const String bookingConfirmed = 'booking_confirmed';
  static const String bookingCancelled = 'booking_cancelled';
  static const String bookingRejected = 'booking_rejected';
  static const String ratingSubmitted = 'rating_submitted';
  static const String requestPosted = 'request_posted';
  static const String requestCancelled = 'request_cancelled';
  static const String tripStarted = 'trip_started';
  static const String tripCompleted = 'trip_completed';
  static const String tripCancelled = 'trip_cancelled';
  static const String userBlocked = 'user_blocked';
  static const String userUnblocked = 'user_unblocked';
  static const String userReported = 'user_reported';
  static const String favoriteAdded = 'favorite_added';
  static const String favoriteRemoved = 'favorite_removed';

  static List<String> get all => [
    ridePosted,
    rideCancelled,
    rideCompleted,
    bookingCreated,
    bookingConfirmed,
    bookingCancelled,
    bookingRejected,
    ratingSubmitted,
    requestPosted,
    requestCancelled,
    tripStarted,
    tripCompleted,
    tripCancelled,
    userBlocked,
    userUnblocked,
    userReported,
    favoriteAdded,
    favoriteRemoved,
  ];
}
