class DeviceTokenModel {
  final String id;
  final String uid;
  final String token;
  final String platform; // 'android', 'ios', 'web', 'macos', 'windows'
  final String? deviceModel;
  final String? appVersion;
  final bool isActive;
  final DateTime createdAt;
  final DateTime lastSeenAt;

  const DeviceTokenModel({
    required this.id,
    required this.uid,
    required this.token,
    required this.platform,
    this.deviceModel,
    this.appVersion,
    this.isActive = true,
    required this.createdAt,
    required this.lastSeenAt,
  });

  DeviceTokenModel copyWith({
    String? id,
    String? uid,
    String? token,
    String? platform,
    String? deviceModel,
    String? appVersion,
    bool? isActive,
    DateTime? createdAt,
    DateTime? lastSeenAt,
  }) {
    return DeviceTokenModel(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      token: token ?? this.token,
      platform: platform ?? this.platform,
      deviceModel: deviceModel ?? this.deviceModel,
      appVersion: appVersion ?? this.appVersion,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'uid': uid,
      'token': token,
      'platform': platform,
      'deviceModel': deviceModel,
      'appVersion': appVersion,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'lastSeenAt': lastSeenAt.toIso8601String(),
    };
  }

  factory DeviceTokenModel.fromJson(Map<String, dynamic> json) {
    return DeviceTokenModel(
      id: json['id'] as String,
      uid: json['uid'] as String? ?? '',
      token: json['token'] as String? ?? '',
      platform: json['platform'] as String? ?? 'android',
      deviceModel: json['deviceModel'] as String?,
      appVersion: json['appVersion'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'] as String) : DateTime.now(),
      lastSeenAt: json['lastSeenAt'] != null ? DateTime.parse(json['lastSeenAt'] as String) : DateTime.now(),
    );
  }
}
