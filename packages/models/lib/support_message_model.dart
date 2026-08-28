import 'package:core/core.dart';

class SupportMessageModel {
  final String id;
  final String ticketId;
  final String senderId;
  final String senderName;
  final UserRole senderRole;
  final String message;
  final bool isInternalNote;
  final DateTime timestamp;

  const SupportMessageModel({
    required this.id,
    required this.ticketId,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    required this.message,
    this.isInternalNote = false,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ticketId': ticketId,
      'senderId': senderId,
      'senderName': senderName,
      'senderRole': senderRole.toValue(),
      'message': message,
      'isInternalNote': isInternalNote,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory SupportMessageModel.fromJson(Map<String, dynamic> json) {
    return SupportMessageModel(
      id: json['id'] as String,
      ticketId: json['ticketId'] as String,
      senderId: json['senderId'] as String,
      senderName: json['senderName'] as String? ?? 'User',
      senderRole: UserRole.fromValue(json['senderRole'] as String? ?? 'customer'),
      message: json['message'] as String? ?? '',
      isInternalNote: json['isInternalNote'] as bool? ?? false,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
    );
  }
}
