class EmergencyContact {
  final String? id;
  final String userId;
  final String contactName;
  final String contactNumber;
  final String relationship;
  final DateTime? createdAt;

  EmergencyContact({
    this.id,
    required this.userId,
    required this.contactName,
    required this.contactNumber,
    required this.relationship,
    this.createdAt,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'contact_name': contactName,
      'contact_number': contactNumber,
      'relationship': relationship,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  // Create from JSON
  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      id: json['id'] as String?,
      userId: json['user_id'] as String? ?? '',
      contactName: json['contact_name'] as String? ?? '',
      contactNumber: json['contact_number'] as String? ?? '',
      relationship: json['relationship'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  // Copy with modifications
  EmergencyContact copyWith({
    String? id,
    String? userId,
    String? contactName,
    String? contactNumber,
    String? relationship,
    DateTime? createdAt,
  }) {
    return EmergencyContact(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      contactName: contactName ?? this.contactName,
      contactNumber: contactNumber ?? this.contactNumber,
      relationship: relationship ?? this.relationship,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'EmergencyContact(id: $id, name: $contactName, relationship: $relationship)';
  }
}

// Common relationships
class EmergencyContactRelationships {
  static const String parent = 'Parent';
  static const String spouse = 'Spouse';
  static const String sibling = 'Sibling';
  static const String child = 'Child';
  static const String friend = 'Friend';
  static const String relative = 'Relative';
  static const String other = 'Other';

  static List<String> get all => [
    parent,
    spouse,
    sibling,
    child,
    friend,
    relative,
    other,
  ];
}
