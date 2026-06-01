class Booking {
  final String? id;
  final String driverId;
  final String passengerId;
  final String? ridePostId;
  final String? passengerRequestId;
  final int requestedSeats;
  final String status; // 'pending', 'accepted', 'rejected', 'confirmed', 'cancelled', 'completed'
  final DateTime? createdAt;
  final DateTime? acceptedAt;
  final DateTime? confirmedAt;
  final DateTime? completedAt;
  final String? driverName;
  final String? passengerName;
  final String? driverMobile;
  final String? passengerMobile;
  final String? route;
  final String? travelDate;
  final String? travelTime;

  Booking({
    this.id,
    required this.driverId,
    required this.passengerId,
    this.ridePostId,
    this.passengerRequestId,
    required this.requestedSeats,
    this.status = 'pending',
    this.createdAt,
    this.acceptedAt,
    this.confirmedAt,
    this.completedAt,
    this.driverName,
    this.passengerName,
    this.driverMobile,
    this.passengerMobile,
    this.route,
    this.travelDate,
    this.travelTime,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'driver_id': driverId,
      'passenger_id': passengerId,
      'ride_post_id': ridePostId,
      'passenger_request_id': passengerRequestId,
      'requested_seats': requestedSeats,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'accepted_at': acceptedAt?.toIso8601String(),
      'confirmed_at': confirmedAt?.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'driver_name': driverName,
      'passenger_name': passengerName,
      'driver_mobile': driverMobile,
      'passenger_mobile': passengerMobile,
      'route': route,
      'travel_date': travelDate,
      'travel_time': travelTime,
    };
  }

  // Create from JSON
  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as String?,
      driverId: json['driver_id'] as String? ?? '',
      passengerId: json['passenger_id'] as String? ?? '',
      ridePostId: json['ride_post_id'] as String?,
      passengerRequestId: json['passenger_request_id'] as String?,
      requestedSeats: json['requested_seats'] as int? ?? 0,
      status: json['status'] as String? ?? 'pending',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      acceptedAt: json['accepted_at'] != null
          ? DateTime.parse(json['accepted_at'] as String)
          : null,
      confirmedAt: json['confirmed_at'] != null
          ? DateTime.parse(json['confirmed_at'] as String)
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      driverName: json['driver_name'] as String?,
      passengerName: json['passenger_name'] as String?,
      driverMobile: json['driver_mobile'] as String?,
      passengerMobile: json['passenger_mobile'] as String?,
      route: json['route'] as String?,
      travelDate: json['travel_date'] as String?,
      travelTime: json['travel_time'] as String?,
    );
  }

  // Copy with modifications
  Booking copyWith({
    String? id,
    String? driverId,
    String? passengerId,
    String? ridePostId,
    String? passengerRequestId,
    int? requestedSeats,
    String? status,
    DateTime? createdAt,
    DateTime? acceptedAt,
    DateTime? confirmedAt,
    DateTime? completedAt,
    String? driverName,
    String? passengerName,
    String? driverMobile,
    String? passengerMobile,
    String? route,
    String? travelDate,
    String? travelTime,
  }) {
    return Booking(
      id: id ?? this.id,
      driverId: driverId ?? this.driverId,
      passengerId: passengerId ?? this.passengerId,
      ridePostId: ridePostId ?? this.ridePostId,
      passengerRequestId: passengerRequestId ?? this.passengerRequestId,
      requestedSeats: requestedSeats ?? this.requestedSeats,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      completedAt: completedAt ?? this.completedAt,
      driverName: driverName ?? this.driverName,
      passengerName: passengerName ?? this.passengerName,
      driverMobile: driverMobile ?? this.driverMobile,
      passengerMobile: passengerMobile ?? this.passengerMobile,
      route: route ?? this.route,
      travelDate: travelDate ?? this.travelDate,
      travelTime: travelTime ?? this.travelTime,
    );
  }

  bool get isPending => status == 'pending';
  bool get isAccepted => status == 'accepted';
  bool get isRejected => status == 'rejected';
  bool get isConfirmed => status == 'confirmed';
  bool get isCancelled => status == 'cancelled';
  bool get isCompleted => status == 'completed';

  @override
  String toString() {
    return 'Booking(id: $id, driver: $driverId, passenger: $passengerId, status: $status)';
  }
}
