class BlockedUser {
  final String? id;
  final String blockerId;
  final String blockedUserId;
  final DateTime? createdAt;
  final String? blockerName;
  final String? blockedUserName;

  BlockedUser({
    this.id,
    required this.blockerId,
    required this.blockedUserId,
    this.createdAt,
    this.blockerName,
    this.blockedUserName,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'blocker_id': blockerId,
      'blocked_user_id': blockedUserId,
      'created_at': createdAt?.toIso8601String(),
      'blocker_name': blockerName,
      'blocked_user_name': blockedUserName,
    };
  }

  // Create from JSON
  factory BlockedUser.fromJson(Map<String, dynamic> json) {
    return BlockedUser(
      id: json['id'] as String?,
      blockerId: json['blocker_id'] as String? ?? '',
      blockedUserId: json['blocked_user_id'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      blockerName: json['blocker_name'] as String?,
      blockedUserName: json['blocked_user_name'] as String?,
    );
  }

  // Copy with modifications
  BlockedUser copyWith({
    String? id,
    String? blockerId,
    String? blockedUserId,
    DateTime? createdAt,
    String? blockerName,
    String? blockedUserName,
  }) {
    return BlockedUser(
      id: id ?? this.id,
      blockerId: blockerId ?? this.blockerId,
      blockedUserId: blockedUserId ?? this.blockedUserId,
      createdAt: createdAt ?? this.createdAt,
      blockerName: blockerName ?? this.blockerName,
      blockedUserName: blockedUserName ?? this.blockedUserName,
    );
  }

  @override
  String toString() {
    return 'BlockedUser(id: $id, blocker: $blockerId, blocked: $blockedUserId)';
  }
}
