class RideHistory {
  final String? id;
  final String? rideId;
  final String driverId;
  final String passengerId;
  final String route;
  final String travelDate;
  final String travelTime;
  final String status; // 'completed', 'cancelled'
  final DateTime? createdAt;
  final DateTime? completedAt;
  final String? driverName;
  final String? passengerName;
  final String? vehicleName;
  final String? vehicleNumber;
  final int? fareAmount;
  final int? seatsBooked;
  final double? driverRating;
  final double? passengerRating;
  final String? cancellationReason;
  final String? cancelledBy;

  RideHistory({
    this.id,
    this.rideId,
    required this.driverId,
    required this.passengerId,
    required this.route,
    required this.travelDate,
    required this.travelTime,
    required this.status,
    this.createdAt,
    this.completedAt,
    this.driverName,
    this.passengerName,
    this.vehicleName,
    this.vehicleNumber,
    this.fareAmount,
    this.seatsBooked,
    this.driverRating,
    this.passengerRating,
    this.cancellationReason,
    this.cancelledBy,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ride_id': rideId,
      'driver_id': driverId,
      'passenger_id': passengerId,
      'route': route,
      'travel_date': travelDate,
      'travel_time': travelTime,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'driver_name': driverName,
      'passenger_name': passengerName,
      'vehicle_name': vehicleName,
      'vehicle_number': vehicleNumber,
      'fare_amount': fareAmount,
      'seats_booked': seatsBooked,
      'driver_rating': driverRating,
      'passenger_rating': passengerRating,
      'cancellation_reason': cancellationReason,
      'cancelled_by': cancelledBy,
    };
  }

  // Create from JSON
  factory RideHistory.fromJson(Map<String, dynamic> json) {
    return RideHistory(
      id: json['id'] as String?,
      rideId: json['ride_id'] as String?,
      driverId: json['driver_id'] as String? ?? '',
      passengerId: json['passenger_id'] as String? ?? '',
      route: json['route'] as String? ?? '',
      travelDate: json['travel_date'] as String? ?? '',
      travelTime: json['travel_time'] as String? ?? '',
      status: json['status'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      driverName: json['driver_name'] as String?,
      passengerName: json['passenger_name'] as String?,
      vehicleName: json['vehicle_name'] as String?,
      vehicleNumber: json['vehicle_number'] as String?,
      fareAmount: json['fare_amount'] as int?,
      seatsBooked: json['seats_booked'] as int?,
      driverRating: (json['driver_rating'] as num?)?.toDouble(),
      passengerRating: (json['passenger_rating'] as num?)?.toDouble(),
      cancellationReason: json['cancellation_reason'] as String?,
      cancelledBy: json['cancelled_by'] as String?,
    );
  }

  // Copy with modifications
  RideHistory copyWith({
    String? id,
    String? rideId,
    String? driverId,
    String? passengerId,
    String? route,
    String? travelDate,
    String? travelTime,
    String? status,
    DateTime? createdAt,
    DateTime? completedAt,
    String? driverName,
    String? passengerName,
    String? vehicleName,
    String? vehicleNumber,
    int? fareAmount,
    int? seatsBooked,
    double? driverRating,
    double? passengerRating,
    String? cancellationReason,
    String? cancelledBy,
  }) {
    return RideHistory(
      id: id ?? this.id,
      rideId: rideId ?? this.rideId,
      driverId: driverId ?? this.driverId,
      passengerId: passengerId ?? this.passengerId,
      route: route ?? this.route,
      travelDate: travelDate ?? this.travelDate,
      travelTime: travelTime ?? this.travelTime,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      driverName: driverName ?? this.driverName,
      passengerName: passengerName ?? this.passengerName,
      vehicleName: vehicleName ?? this.vehicleName,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      fareAmount: fareAmount ?? this.fareAmount,
      seatsBooked: seatsBooked ?? this.seatsBooked,
      driverRating: driverRating ?? this.driverRating,
      passengerRating: passengerRating ?? this.passengerRating,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      cancelledBy: cancelledBy ?? this.cancelledBy,
    );
  }

  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';

  @override
  String toString() {
    return 'RideHistory(id: $id, route: $route, status: $status)';
  }
}
