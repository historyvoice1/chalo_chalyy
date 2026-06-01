class DriverStatistics {
  final String? id;
  final String driverId;
  final int completedTrips;
  final int cancelledTrips;
  final int totalPassengers;
  final double averageRating;
  final int totalEarnings;
  final int monthlyEarnings;
  final int weeklyEarnings;
  final double acceptanceRate;
  final int responseTime; // in minutes
  final DateTime? createdAt;
  final DateTime? updatedAt;

  DriverStatistics({
    this.id,
    required this.driverId,
    this.completedTrips = 0,
    this.cancelledTrips = 0,
    this.totalPassengers = 0,
    this.averageRating = 0.0,
    this.totalEarnings = 0,
    this.monthlyEarnings = 0,
    this.weeklyEarnings = 0,
    this.acceptanceRate = 0.0,
    this.responseTime = 0,
    this.createdAt,
    this.updatedAt,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'driver_id': driverId,
      'completed_trips': completedTrips,
      'cancelled_trips': cancelledTrips,
      'total_passengers': totalPassengers,
      'average_rating': averageRating,
      'total_earnings': totalEarnings,
      'monthly_earnings': monthlyEarnings,
      'weekly_earnings': weeklyEarnings,
      'acceptance_rate': acceptanceRate,
      'response_time': responseTime,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  // Create from JSON
  factory DriverStatistics.fromJson(Map<String, dynamic> json) {
    return DriverStatistics(
      id: json['id'] as String?,
      driverId: json['driver_id'] as String? ?? '',
      completedTrips: json['completed_trips'] as int? ?? 0,
      cancelledTrips: json['cancelled_trips'] as int? ?? 0,
      totalPassengers: json['total_passengers'] as int? ?? 0,
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0.0,
      totalEarnings: json['total_earnings'] as int? ?? 0,
      monthlyEarnings: json['monthly_earnings'] as int? ?? 0,
      weeklyEarnings: json['weekly_earnings'] as int? ?? 0,
      acceptanceRate: (json['acceptance_rate'] as num?)?.toDouble() ?? 0.0,
      responseTime: json['response_time'] as int? ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  // Copy with modifications
  DriverStatistics copyWith({
    String? id,
    String? driverId,
    int? completedTrips,
    int? cancelledTrips,
    int? totalPassengers,
    double? averageRating,
    int? totalEarnings,
    int? monthlyEarnings,
    int? weeklyEarnings,
    double? acceptanceRate,
    int? responseTime,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DriverStatistics(
      id: id ?? this.id,
      driverId: driverId ?? this.driverId,
      completedTrips: completedTrips ?? this.completedTrips,
      cancelledTrips: cancelledTrips ?? this.cancelledTrips,
      totalPassengers: totalPassengers ?? this.totalPassengers,
      averageRating: averageRating ?? this.averageRating,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      monthlyEarnings: monthlyEarnings ?? this.monthlyEarnings,
      weeklyEarnings: weeklyEarnings ?? this.weeklyEarnings,
      acceptanceRate: acceptanceRate ?? this.acceptanceRate,
      responseTime: responseTime ?? this.responseTime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  int get totalTrips => completedTrips + cancelledTrips;
  
  double get cancellationRate {
    if (totalTrips == 0) return 0.0;
    return (cancelledTrips / totalTrips) * 100;
  }

  String get performanceLevel {
    if (averageRating >= 4.5 && acceptanceRate >= 80) return 'Excellent';
    if (averageRating >= 4.0 && acceptanceRate >= 70) return 'Very Good';
    if (averageRating >= 3.5 && acceptanceRate >= 60) return 'Good';
    if (averageRating >= 3.0 && acceptanceRate >= 50) return 'Average';
    return 'Below Average';
  }

  @override
  String toString() {
    return 'DriverStatistics(driver: $driverId, trips: $completedTrips, rating: $averageRating)';
  }
}
