class UserReport {
  final String? id;
  final String reporterId;
  final String reportedUserId;
  final String reason;
  final String? details;
  final String status; // 'pending', 'reviewed', 'resolved', 'dismissed'
  final DateTime? createdAt;
  final DateTime? reviewedAt;
  final String? reviewedBy;
  final String? adminNotes;

  UserReport({
    this.id,
    required this.reporterId,
    required this.reportedUserId,
    required this.reason,
    this.details,
    this.status = 'pending',
    this.createdAt,
    this.reviewedAt,
    this.reviewedBy,
    this.adminNotes,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reporter_id': reporterId,
      'reported_user_id': reportedUserId,
      'reason': reason,
      'details': details,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'reviewed_at': reviewedAt?.toIso8601String(),
      'reviewed_by': reviewedBy,
      'admin_notes': adminNotes,
    };
  }

  // Create from JSON
  factory UserReport.fromJson(Map<String, dynamic> json) {
    return UserReport(
      id: json['id'] as String?,
      reporterId: json['reporter_id'] as String? ?? '',
      reportedUserId: json['reported_user_id'] as String? ?? '',
      reason: json['reason'] as String? ?? '',
      details: json['details'] as String?,
      status: json['status'] as String? ?? 'pending',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      reviewedAt: json['reviewed_at'] != null
          ? DateTime.parse(json['reviewed_at'] as String)
          : null,
      reviewedBy: json['reviewed_by'] as String?,
      adminNotes: json['admin_notes'] as String?,
    );
  }

  // Copy with modifications
  UserReport copyWith({
    String? id,
    String? reporterId,
    String? reportedUserId,
    String? reason,
    String? details,
    String? status,
    DateTime? createdAt,
    DateTime? reviewedAt,
    String? reviewedBy,
    String? adminNotes,
  }) {
    return UserReport(
      id: id ?? this.id,
      reporterId: reporterId ?? this.reporterId,
      reportedUserId: reportedUserId ?? this.reportedUserId,
      reason: reason ?? this.reason,
      details: details ?? this.details,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      adminNotes: adminNotes ?? this.adminNotes,
    );
  }

  bool get isPending => status == 'pending';
  bool get isReviewed => status == 'reviewed';
  bool get isResolved => status == 'resolved';
  bool get isDismissed => status == 'dismissed';

  @override
  String toString() {
    return 'UserReport(id: $id, reason: $reason, status: $status)';
  }
}

// Report Reasons
class ReportReasons {
  static const String fakeInformation = 'Fake Information';
  static const String noShow = 'No Show';
  static const String wrongContactDetails = 'Wrong Contact Details';
  static const String misbehavior = 'Misbehavior';
  static const String fraudulentActivity = 'Fraudulent Activity';
  static const String spam = 'Spam';
  static const String other = 'Other';

  static List<String> get all => [
    fakeInformation,
    noShow,
    wrongContactDetails,
    misbehavior,
    fraudulentActivity,
    spam,
    other,
  ];
}
