class RecentSearch {
  final String? id;
  final String userId;
  final String fromCity;
  final String toCity;
  final DateTime? searchedAt;

  RecentSearch({
    this.id,
    required this.userId,
    required this.fromCity,
    required this.toCity,
    this.searchedAt,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'from_city': fromCity,
      'to_city': toCity,
      'searched_at': searchedAt?.toIso8601String(),
    };
  }

  // Create from JSON
  factory RecentSearch.fromJson(Map<String, dynamic> json) {
    return RecentSearch(
      id: json['id'] as String?,
      userId: json['user_id'] as String? ?? '',
      fromCity: json['from_city'] as String? ?? '',
      toCity: json['to_city'] as String? ?? '',
      searchedAt: json['searched_at'] != null
          ? DateTime.parse(json['searched_at'] as String)
          : null,
    );
  }

  // Copy with modifications
  RecentSearch copyWith({
    String? id,
    String? userId,
    String? fromCity,
    String? toCity,
    DateTime? searchedAt,
  }) {
    return RecentSearch(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      fromCity: fromCity ?? this.fromCity,
      toCity: toCity ?? this.toCity,
      searchedAt: searchedAt ?? this.searchedAt,
    );
  }

  String get routeName => '$fromCity → $toCity';

  @override
  String toString() {
    return 'RecentSearch(id: $id, route: $routeName)';
  }
}
