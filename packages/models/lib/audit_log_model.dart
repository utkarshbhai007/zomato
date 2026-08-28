import 'package:core/core.dart';

class AuditLogModel {
  final String id;
  final String actorId;
  final UserRole actorRole;
  final String? actorEmail;
  final String action; // e.g. 'APPROVE_RESTAURANT', 'SUSPEND_RIDER', 'REFUND_ORDER', 'UPDATE_SETTINGS'
  final String resourceType; // 'restaurant', 'rider', 'order', 'user', 'settings', 'coupon'
  final String resourceId;
  final Map<String, dynamic>? beforeState;
  final Map<String, dynamic>? afterState;
  final String? ipAddress;
  final String? userAgent;
  final DateTime timestamp;

  const AuditLogModel({
    required this.id,
    required this.actorId,
    required this.actorRole,
    this.actorEmail,
    required this.action,
    required this.resourceType,
    required this.resourceId,
    this.beforeState,
    this.afterState,
    this.ipAddress,
    this.userAgent,
    required this.timestamp,
  });

  AuditLogModel copyWith({
    String? id,
    String? actorId,
    UserRole? actorRole,
    String? actorEmail,
    String? action,
    String? resourceType,
    String? resourceId,
    Map<String, dynamic>? beforeState,
    Map<String, dynamic>? afterState,
    String? ipAddress,
    String? userAgent,
    DateTime? timestamp,
  }) {
    return AuditLogModel(
      id: id ?? this.id,
      actorId: actorId ?? this.actorId,
      actorRole: actorRole ?? this.actorRole,
      actorEmail: actorEmail ?? this.actorEmail,
      action: action ?? this.action,
      resourceType: resourceType ?? this.resourceType,
      resourceId: resourceId ?? this.resourceId,
      beforeState: beforeState ?? this.beforeState,
      afterState: afterState ?? this.afterState,
      ipAddress: ipAddress ?? this.ipAddress,
      userAgent: userAgent ?? this.userAgent,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'actorId': actorId,
      'actorRole': actorRole.toValue(),
      'actorEmail': actorEmail,
      'action': action,
      'resourceType': resourceType,
      'resourceId': resourceId,
      'beforeState': beforeState,
      'afterState': afterState,
      'ipAddress': ipAddress,
      'userAgent': userAgent,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory AuditLogModel.fromJson(Map<String, dynamic> json) {
    return AuditLogModel(
      id: json['id'] as String,
      actorId: json['actorId'] as String? ?? '',
      actorRole: json['actorRole'] != null ? UserRole.fromValue(json['actorRole'] as String) : UserRole.admin,
      actorEmail: json['actorEmail'] as String?,
      action: json['action'] as String? ?? '',
      resourceType: json['resourceType'] as String? ?? '',
      resourceId: json['resourceId'] as String? ?? '',
      beforeState: json['beforeState'] as Map<String, dynamic>?,
      afterState: json['afterState'] as Map<String, dynamic>?,
      ipAddress: json['ipAddress'] as String?,
      userAgent: json['userAgent'] as String?,
      timestamp: json['timestamp'] != null ? DateTime.parse(json['timestamp'] as String) : DateTime.now(),
    );
  }
}
