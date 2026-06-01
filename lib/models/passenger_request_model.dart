class PassengerRequest {
  final String? id;
  final String passengerId;
  final String fromCity;
  final String toCity;
  final DateTime travelDate;
  final String travelDay;
  final String travelTime;
  final String mobileNumber;
  final int passengerCount;
  final String status; // 'active', 'expired', 'completed', 'cancelled'
  final DateTime? createdAt;
  final DateTime? expiresAt;

  PassengerRequest({
    this.id,
    required this.passengerId,
    required this.fromCity,
    required this.toCity,
    required this.travelDate,
    required this.travelDay,
    required this.travelTime,
    required this.mobileNumber,
    required this.passengerCount,
    this.status = 'active',
    this.createdAt,
    this.expiresAt,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'passenger_id': passengerId,
      'from_city': fromCity,
      'to_city': toCity,
      'travel_date': travelDate.toIso8601String(),
      'travel_day': travelDay,
      'travel_time': travelTime,
      'mobile_number': mobileNumber,
      'passenger_count': passengerCount,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'expires_at': expiresAt?.toIso8601String(),
    };
  }

  // Create from JSON
  factory PassengerRequest.fromJson(Map<String, dynamic> json) {
    return PassengerRequest(
      id: json['id'] as String?,
      passengerId: json['passenger_id'] as String? ?? '',
      fromCity: json['from_city'] as String? ?? '',
      toCity: json['to_city'] as String? ?? '',
      travelDate: json['travel_date'] != null
          ? DateTime.parse(json['travel_date'] as String)
          : DateTime.now(),
      travelDay: json['travel_day'] as String? ?? '',
      travelTime: json['travel_time'] as String? ?? '',
      mobileNumber: json['mobile_number'] as String? ?? '',
      passengerCount: json['passenger_count'] as int? ?? 0,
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
  PassengerRequest copyWith({
    String? id,
    String? passengerId,
    String? fromCity,
    String? toCity,
    DateTime? travelDate,
    String? travelDay,
    String? travelTime,
    String? mobileNumber,
    int? passengerCount,
    String? status,
    DateTime? createdAt,
    DateTime? expiresAt,
  }) {
    return PassengerRequest(
      id: id ?? this.id,
      passengerId: passengerId ?? this.passengerId,
      fromCity: fromCity ?? this.fromCity,
      toCity: toCity ?? this.toCity,
      travelDate: travelDate ?? this.travelDate,
      travelDay: travelDay ?? this.travelDay,
      travelTime: travelTime ?? this.travelTime,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      passengerCount: passengerCount ?? this.passengerCount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  bool get isExpired => status == 'expired' || (expiresAt?.isBefore(DateTime.now()) ?? false);
  bool get isActive => status == 'active' && !isExpired;

  @override
  String toString() {
    return 'PassengerRequest(id: $id, from: $fromCity, to: $toCity, date: $travelDate)';
  }
}
