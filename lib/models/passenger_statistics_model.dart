class PassengerStatistics {
  final String? id;
  final String passengerId;
  final int completedTrips;
  final int cancelledTrips;
  final double averageRating;
  final double bookingSuccessRate;
  final DateTime? joinedDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PassengerStatistics({
    this.id,
    required this.passengerId,
    this.completedTrips = 0,
    this.cancelledTrips = 0,
    this.averageRating = 0.0,
    this.bookingSuccessRate = 0.0,
    this.joinedDate,
    this.createdAt,
    this.updatedAt,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'passenger_id': passengerId,
      'completed_trips': completedTrips,
      'cancelled_trips': cancelledTrips,
      'average_rating': averageRating,
      'booking_success_rate': bookingSuccessRate,
      'joined_date': joinedDate?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  // Create from JSON
  factory PassengerStatistics.fromJson(Map<String, dynamic> json) {
    return PassengerStatistics(
      id: json['id'] as String?,
      passengerId: json['passenger_id'] as String? ?? '',
      completedTrips: json['completed_trips'] as int? ?? 0,
      cancelledTrips: json['cancelled_trips'] as int? ?? 0,
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0.0,
      bookingSuccessRate: (json['booking_success_rate'] as num?)?.toDouble() ?? 0.0,
      joinedDate: json['joined_date'] != null
          ? DateTime.parse(json['joined_date'] as String)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  // Copy with modifications
  PassengerStatistics copyWith({
    String? id,
    String? passengerId,
    int? completedTrips,
    int? cancelledTrips,
    double? averageRating,
    double? bookingSuccessRate,
    DateTime? joinedDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PassengerStatistics(
      id: id ?? this.id,
      passengerId: passengerId ?? this.passengerId,
      completedTrips: completedTrips ?? this.completedTrips,
      cancelledTrips: cancelledTrips ?? this.cancelledTrips,
      averageRating: averageRating ?? this.averageRating,
      bookingSuccessRate: bookingSuccessRate ?? this.bookingSuccessRate,
      joinedDate: joinedDate ?? this.joinedDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  int get totalTrips => completedTrips + cancelledTrips;
  
  double get cancellationRate {
    if (totalTrips == 0) return 0.0;
    return (cancelledTrips / totalTrips) * 100;
  }

  String get reliabilityLevel {
    if (averageRating >= 4.5 && bookingSuccessRate >= 90) return 'Excellent';
    if (averageRating >= 4.0 && bookingSuccessRate >= 80) return 'Very Good';
    if (averageRating >= 3.5 && bookingSuccessRate >= 70) return 'Good';
    if (averageRating >= 3.0 && bookingSuccessRate >= 60) return 'Average';
    return 'Below Average';
  }

  @override
  String toString() {
    return 'PassengerStatistics(passenger: $passengerId, trips: $completedTrips, rating: $averageRating)';
  }
}
