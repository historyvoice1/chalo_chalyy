class City {
  final String? id;
  final String cityName;
  final String province;
  final double? latitude;
  final double? longitude;

  City({
    this.id,
    required this.cityName,
    required this.province,
    this.latitude,
    this.longitude,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'city_name': cityName,
      'province': province,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  // Create from JSON
  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      id: json['id'] as String?,
      cityName: json['city_name'] as String? ?? '',
      province: json['province'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  @override
  String toString() => cityName;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is City &&
          runtimeType == other.runtimeType &&
          cityName == other.cityName;

  @override
  int get hashCode => cityName.hashCode;
}
