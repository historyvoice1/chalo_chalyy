class Trip {
  final String? id;
  final String bookingId;
  final String driverId;
  final String passengerId;
  final String status; // 'upcoming', 'in_progress', 'completed', 'cancelled'
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;
  final String? cancellationReason;
  final String? cancelledBy;
  final String? route;
  final String? travelDate;
  final String? travelTime;

  Trip({
    this.id,
    required this.bookingId,
    required this.driverId,
    required this.passengerId,
    this.status = 'upcoming',
    this.startedAt,
    this.completedAt,
    this.cancelledAt,
    this.cancellationReason,
    this.cancelledBy,
    this.route,
    this.travelDate,
    this.travelTime,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'booking_id': bookingId,
      'driver_id': driverId,
      'passenger_id': passengerId,
      'status': status,
      'started_at': startedAt?.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'cancelled_at': cancelledAt?.toIso8601String(),
      'cancellation_reason': cancellationReason,
      'cancelled_by': cancelledBy,
      'route': route,
      'travel_date': travelDate,
      'travel_time': travelTime,
    };
  }

  // Create from JSON
  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'] as String?,
      bookingId: json['booking_id'] as String? ?? '',
      driverId: json['driver_id'] as String? ?? '',
      passengerId: json['passenger_id'] as String? ?? '',
      status: json['status'] as String? ?? 'upcoming',
      startedAt: json['started_at'] != null
          ? DateTime.parse(json['started_at'] as String)
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      cancelledAt: json['cancelled_at'] != null
          ? DateTime.parse(json['cancelled_at'] as String)
          : null,
      cancellationReason: json['cancellation_reason'] as String?,
      cancelledBy: json['cancelled_by'] as String?,
      route: json['route'] as String?,
      travelDate: json['travel_date'] as String?,
      travelTime: json['travel_time'] as String?,
    );
  }

  // Copy with modifications
  Trip copyWith({
    String? id,
    String? bookingId,
    String? driverId,
    String? passengerId,
    String? status,
    DateTime? startedAt,
    DateTime? completedAt,
    DateTime? cancelledAt,
    String? cancellationReason,
    String? cancelledBy,
    String? route,
    String? travelDate,
    String? travelTime,
  }) {
    return Trip(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      driverId: driverId ?? this.driverId,
      passengerId: passengerId ?? this.passengerId,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      cancelledBy: cancelledBy ?? this.cancelledBy,
      route: route ?? this.route,
      travelDate: travelDate ?? this.travelDate,
      travelTime: travelTime ?? this.travelTime,
    );
  }

  bool get isUpcoming => status == 'upcoming';
  bool get isInProgress => status == 'in_progress';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';

  @override
  String toString() {
    return 'Trip(id: $id, booking: $bookingId, status: $status)';
  }
}
