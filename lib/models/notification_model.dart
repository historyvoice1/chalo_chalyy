import 'dart:convert';
import 'package:intl/intl.dart';

class NotificationModel {
  final String? id;
  final String userId;
  final String title;
  final String message;
  final String type; // 'ride_request', 'passenger_request', 'accepted', 'rejected', 'confirmed', 'completed'
  final bool isRead;
  final DateTime? createdAt;
  final String? relatedId; // ID of related ride/request
  final Map<String, dynamic>? metadata; // Additional data

  NotificationModel({
    this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    this.isRead = false,
    this.createdAt,
    this.relatedId,
    this.metadata,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'message': message,
      'type': type,
      'is_read': isRead ? 1 : 0,
      'created_at': createdAt?.toIso8601String(),
      'related_id': relatedId,
      'metadata': metadata != null ? jsonEncode(metadata) : null,
    };
  }

  // Create from JSON
  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String?,
      userId: json['user_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      type: json['type'] as String? ?? '',
      isRead: (json['is_read'] as int? ?? 0) == 1,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      relatedId: json['related_id'] as String?,
      metadata: json['metadata'] != null
          ? jsonDecode(json['metadata'] as String)
          : null,
    );
  }

  // Copy with modifications
  NotificationModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? message,
    String? type,
    bool? isRead,
    DateTime? createdAt,
    String? relatedId,
    Map<String, dynamic>? metadata,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      relatedId: relatedId ?? this.relatedId,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  String toString() {
    return 'NotificationModel(id: $id, title: $title, type: $type, isRead: $isRead)';
  }
}
