class SavedRoute {
  final String? id;
  final String userId;
  final String fromCity;
  final String toCity;
  final DateTime? createdAt;

  SavedRoute({
    this.id,
    required this.userId,
    required this.fromCity,
    required this.toCity,
    this.createdAt,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'from_city': fromCity,
      'to_city': toCity,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  // Create from JSON
  factory SavedRoute.fromJson(Map<String, dynamic> json) {
    return SavedRoute(
      id: json['id'] as String?,
      userId: json['user_id'] as String? ?? '',
      fromCity: json['from_city'] as String? ?? '',
      toCity: json['to_city'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  // Copy with modifications
  SavedRoute copyWith({
    String? id,
    String? userId,
    String? fromCity,
    String? toCity,
    DateTime? createdAt,
  }) {
    return SavedRoute(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      fromCity: fromCity ?? this.fromCity,
      toCity: toCity ?? this.toCity,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String get routeName => '$fromCity → $toCity';

  @override
  String toString() {
    return 'SavedRoute(id: $id, route: $routeName)';
  }
}
