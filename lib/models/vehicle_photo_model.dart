class VehiclePhoto {
  final String? id;
  final String driverId;
  final String imageUrl;
  final String imageType; // 'front', 'side', 'interior'
  final DateTime? uploadedAt;

  VehiclePhoto({
    this.id,
    required this.driverId,
    required this.imageUrl,
    required this.imageType,
    this.uploadedAt,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'driver_id': driverId,
      'image_url': imageUrl,
      'image_type': imageType,
      'uploaded_at': uploadedAt?.toIso8601String(),
    };
  }

  // Create from JSON
  factory VehiclePhoto.fromJson(Map<String, dynamic> json) {
    return VehiclePhoto(
      id: json['id'] as String?,
      driverId: json['driver_id'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      imageType: json['image_type'] as String? ?? '',
      uploadedAt: json['uploaded_at'] != null
          ? DateTime.parse(json['uploaded_at'] as String)
          : null,
    );
  }

  // Copy with modifications
  VehiclePhoto copyWith({
    String? id,
    String? driverId,
    String? imageUrl,
    String? imageType,
    DateTime? uploadedAt,
  }) {
    return VehiclePhoto(
      id: id ?? this.id,
      driverId: driverId ?? this.driverId,
      imageUrl: imageUrl ?? this.imageUrl,
      imageType: imageType ?? this.imageType,
      uploadedAt: uploadedAt ?? this.uploadedAt,
    );
  }

  bool get isFront => imageType == VehiclePhotoTypes.front;
  bool get isSide => imageType == VehiclePhotoTypes.side;
  bool get isInterior => imageType == VehiclePhotoTypes.interior;

  @override
  String toString() {
    return 'VehiclePhoto(id: $id, type: $imageType)';
  }
}

// Vehicle photo types
class VehiclePhotoTypes {
  static const String front = 'front';
  static const String side = 'side';
  static const String interior = 'interior';

  static List<String> get all => [front, side, interior];
  
  static String getDisplayName(String type) {
    switch (type) {
      case front:
        return 'Front View';
      case side:
        return 'Side View';
      case interior:
        return 'Interior View';
      default:
        return 'Unknown';
    }
  }
}
