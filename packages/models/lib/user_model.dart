import 'package:core/core.dart';

class UserModel {
  final String uid;
  final UserRole role;
  final String name;
  final String phone;
  final String? email;
  final String? profilePhotoUrl;
  final bool isActive;
  final DateTime createdAt;

  const UserModel({
    required this.uid,
    required this.role,
    required this.name,
    required this.phone,
    this.email,
    this.profilePhotoUrl,
    this.isActive = true,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'role': role.toValue(),
      'name': name,
      'phone': phone,
      'email': email,
      'profilePhotoUrl': profilePhotoUrl,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] as String,
      role: UserRole.fromValue(json['role'] as String? ?? 'customer'),
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String?,
      profilePhotoUrl: json['profilePhotoUrl'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }

  UserModel copyWith({
    String? uid,
    UserRole? role,
    String? name,
    String? phone,
    String? email,
    String? profilePhotoUrl,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      role: role ?? this.role,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
