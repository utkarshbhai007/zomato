import 'package:core/core.dart';

class RiderModel {
  final String uid;
  final String name;
  final String phone;
  final String vehicleType; // e.g. Bike, Scooter, Bicycle
  final String vehicleNumber;
  final String licenseNumber;
  final RiderStatus status;
  final bool isOnline;
  final double currentLat;
  final double currentLng;
  final DateTime? lastLocationUpdate;
  final double rating;
  final int totalDeliveries;
  final String? profilePhotoUrl;

  const RiderModel({
    required this.uid,
    required this.name,
    required this.phone,
    required this.vehicleType,
    required this.vehicleNumber,
    required this.licenseNumber,
    required this.status,
    this.isOnline = false,
    required this.currentLat,
    required this.currentLng,
    this.lastLocationUpdate,
    this.rating = 0.0,
    this.totalDeliveries = 0,
    this.profilePhotoUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'phone': phone,
      'vehicleType': vehicleType,
      'vehicleNumber': vehicleNumber,
      'licenseNumber': licenseNumber,
      'status': status.toValue(),
      'isOnline': isOnline,
      'currentLat': currentLat,
      'currentLng': currentLng,
      'lastLocationUpdate': lastLocationUpdate?.toIso8601String(),
      'rating': rating,
      'totalDeliveries': totalDeliveries,
      'profilePhotoUrl': profilePhotoUrl,
    };
  }

  factory RiderModel.fromJson(Map<String, dynamic> json) {
    return RiderModel(
      uid: json['uid'] as String,
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      vehicleType: json['vehicleType'] as String? ?? 'Bike',
      vehicleNumber: json['vehicleNumber'] as String? ?? '',
      licenseNumber: json['licenseNumber'] as String? ?? '',
      status: RiderStatus.fromValue(json['status'] as String? ?? 'pendingKyc'),
      isOnline: json['isOnline'] as bool? ?? false,
      currentLat: (json['currentLat'] as num? ?? 0.0).toDouble(),
      currentLng: (json['currentLng'] as num? ?? 0.0).toDouble(),
      lastLocationUpdate: json['lastLocationUpdate'] != null
          ? DateTime.parse(json['lastLocationUpdate'] as String)
          : null,
      rating: (json['rating'] as num? ?? 0.0).toDouble(),
      totalDeliveries: (json['totalDeliveries'] as num? ?? 0).toInt(),
      profilePhotoUrl: json['profilePhotoUrl'] as String?,
    );
  }
}
