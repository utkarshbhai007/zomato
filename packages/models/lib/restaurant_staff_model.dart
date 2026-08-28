enum StaffRole {
  manager,
  chef,
  cashier,
  biller;

  String toValue() => name;

  static StaffRole fromValue(String value) {
    return StaffRole.values.firstWhere(
      (e) => e.name == value,
      orElse: () => StaffRole.cashier,
    );
  }
}

enum StaffStatus {
  active,
  suspended,
  invited;

  String toValue() => name;

  static StaffStatus fromValue(String value) {
    return StaffStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => StaffStatus.active,
    );
  }
}

class RestaurantStaffModel {
  final String id;
  final String restaurantId;
  final String uid;
  final String name;
  final String phone;
  final String? email;
  final StaffRole role;
  final StaffStatus status;
  final List<String> permissions;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const RestaurantStaffModel({
    required this.id,
    required this.restaurantId,
    required this.uid,
    required this.name,
    required this.phone,
    this.email,
    this.role = StaffRole.cashier,
    this.status = StaffStatus.active,
    this.permissions = const [],
    required this.createdAt,
    this.updatedAt,
  });

  RestaurantStaffModel copyWith({
    String? id,
    String? restaurantId,
    String? uid,
    String? name,
    String? phone,
    String? email,
    StaffRole? role,
    StaffStatus? status,
    List<String>? permissions,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RestaurantStaffModel(
      id: id ?? this.id,
      restaurantId: restaurantId ?? this.restaurantId,
      uid: uid ?? this.uid,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      role: role ?? this.role,
      status: status ?? this.status,
      permissions: permissions ?? this.permissions,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurantId': restaurantId,
      'uid': uid,
      'name': name,
      'phone': phone,
      'email': email,
      'role': role.toValue(),
      'status': status.toValue(),
      'permissions': permissions,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory RestaurantStaffModel.fromJson(Map<String, dynamic> json) {
    return RestaurantStaffModel(
      id: json['id'] as String,
      restaurantId: json['restaurantId'] as String,
      uid: json['uid'] as String,
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String?,
      role: json['role'] != null ? StaffRole.fromValue(json['role'] as String) : StaffRole.cashier,
      status: json['status'] != null ? StaffStatus.fromValue(json['status'] as String) : StaffStatus.active,
      permissions: (json['permissions'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'] as String) : DateTime.now(),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt'] as String) : null,
    );
  }
}
