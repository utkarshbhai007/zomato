class BannerModel {
  final String id;
  final String title;
  final String imageUrl;
  final String? deepLink;
  final bool active;
  final DateTime? startAt;
  final DateTime? endAt;

  const BannerModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    this.deepLink,
    this.active = true,
    this.startAt,
    this.endAt,
  });

  bool get isCurrentlyActive {
    if (!active) return false;
    final now = DateTime.now();
    if (startAt != null && now.isBefore(startAt!)) return false;
    if (endAt != null && now.isAfter(endAt!)) return false;
    return true;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'imageUrl': imageUrl,
      'deepLink': deepLink,
      'active': active,
      'startAt': startAt?.toIso8601String(),
      'endAt': endAt?.toIso8601String(),
    };
  }

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      deepLink: json['deepLink'] as String?,
      active: json['active'] as bool? ?? true,
      startAt: json['startAt'] != null ? DateTime.parse(json['startAt'] as String) : null,
      endAt: json['endAt'] != null ? DateTime.parse(json['endAt'] as String) : null,
    );
  }
}
