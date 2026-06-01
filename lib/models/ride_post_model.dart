class RidePost {
  final String? id;
  final String driverId;
  final String fromCity;
  final String toCity;
  final DateTime travelDate;
  final String travelDay;
  final String travelTime;
  final String mobileNumber;
  final String vehicleName;
  final String vehicleModel;
  final String vehicleNumber;
  final bool acAvailable;
  final int availableSeats;
  final int farePerSeat;
  final String status; // 'active', 'expired', 'completed', 'cancelled'
  final DateTime? createdAt;
  final DateTime? expiresAt;

  RidePost({
    this.id,
    required this.driverId,
    required this.fromCity,
    required this.toCity,
    required this.travelDate,
    required this.travelDay,
    required this.travelTime,
    required this.mobileNumber,
    required this.vehicleName,
    required this.vehicleModel,
    required this.vehicleNumber,
    required this.acAvailable,
    required this.availableSeats,
    required this.farePerSeat,
    this.status = 'active',
    this.createdAt,
    this.expiresAt,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'driver_id': driverId,
      'from_city': fromCity,
      'to_city': toCity,
      'travel_date': travelDate.toIso8601String(),
      'travel_day': travelDay,
      'travel_time': travelTime,
      'mobile_number': mobileNumber,
      'vehicle_name': vehicleName,
      'vehicle_model': vehicleModel,
      'vehicle_number': vehicleNumber,
      'ac_available': acAvailable ? 1 : 0,
      'available_seats': availableSeats,
      'fare_per_seat': farePerSeat,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'expires_at': expiresAt?.toIso8601String(),
    };
  }

  // Create from JSON
  factory RidePost.fromJson(Map<String, dynamic> json) {
    return RidePost(
      id: json['id'] as String?,
      driverId: json['driver_id'] as String? ?? '',
      fromCity: json['from_city'] as String? ?? '',
      toCity: json['to_city'] as String? ?? '',
      travelDate: json['travel_date'] != null
          ? DateTime.parse(json['travel_date'] as String)
          : DateTime.now(),
      travelDay: json['travel_day'] as String? ?? '',
      travelTime: json['travel_time'] as String? ?? '',
      mobileNumber: json['mobile_number'] as String? ?? '',
      vehicleName: json['vehicle_name'] as String? ?? '',
      vehicleModel: json['vehicle_model'] as String? ?? '',
      vehicleNumber: json['vehicle_number'] as String? ?? '',
      acAvailable: (json['ac_available'] as int? ?? 0) == 1,
      availableSeats: json['available_seats'] as int? ?? 0,
      farePerSeat: json['fare_per_seat'] as int? ?? 0,
      status: json['status'] as String? ?? 'active',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      expiresAt: json['expires_at'] != null
          ? DateTime.parse(json['expires_at'] as String)
          : null,
    );
  }

  // Copy with modifications
  RidePost copyWith({
    String? id,
    String? driverId,
    String? fromCity,
    String? toCity,
    DateTime? travelDate,
    String? travelDay,
    String? travelTime,
    String? mobileNumber,
    String? vehicleName,
    String? vehicleModel,
    String? vehicleNumber,
    bool? acAvailable,
    int? availableSeats,
    int? farePerSeat,
    String? status,
    DateTime? createdAt,
    DateTime? expiresAt,
  }) {
    return RidePost(
      id: id ?? this.id,
      driverId: driverId ?? this.driverId,
      fromCity: fromCity ?? this.fromCity,
      toCity: toCity ?? this.toCity,
      travelDate: travelDate ?? this.travelDate,
      travelDay: travelDay ?? this.travelDay,
      travelTime: travelTime ?? this.travelTime,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      vehicleName: vehicleName ?? this.vehicleName,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      acAvailable: acAvailable ?? this.acAvailable,
      availableSeats: availableSeats ?? this.availableSeats,
      farePerSeat: farePerSeat ?? this.farePerSeat,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  bool get isExpired => status == 'expired' || (expiresAt?.isBefore(DateTime.now()) ?? false);
  bool get isActive => status == 'active' && !isExpired;

  @override
  String toString() {
    return 'RidePost(id: $id, from: $fromCity, to: $toCity, date: $travelDate)';
  }
}
