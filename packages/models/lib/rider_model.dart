import 'package:core/core.dart';

class RiderModel {
  final String uid;
  final String name;
  final String phone;
  final String vehicleType; // e.g. Bike, Scooter, Bicycle
  final String vehicleNumber;
  final String vehicleModel;
  final String licenseNumber;
  final String? dob;
  final String? emergencyContact;
  final String? city;
  final String? aadhaarNumber;
  final String? panNumber;
  final String? rcDocumentUrl;
  final String? licenseDocumentUrl;
  final String? bankAccountNumber;
  final String? bankIfscCode;
  final String? bankAccountName;
  final String? bankName;
  final RiderStatus status;
  final bool isOnline;
  final double currentLat;
  final double currentLng;
  final DateTime? lastLocationUpdate;
  final double rating;
  final int totalDeliveries;
  final String? profilePhotoUrl;
  final String? adminRemarks;
  final DateTime? onboardingSubmittedAt;

  const RiderModel({
    required this.uid,
    required this.name,
    required this.phone,
    required this.vehicleType,
    required this.vehicleNumber,
    this.vehicleModel = '',
    required this.licenseNumber,
    this.dob,
    this.emergencyContact,
    this.city,
    this.aadhaarNumber,
    this.panNumber,
    this.rcDocumentUrl,
    this.licenseDocumentUrl,
    this.bankAccountNumber,
    this.bankIfscCode,
    this.bankAccountName,
    this.bankName,
    required this.status,
    this.isOnline = false,
    required this.currentLat,
    required this.currentLng,
    this.lastLocationUpdate,
    this.rating = 0.0,
    this.totalDeliveries = 0,
    this.profilePhotoUrl,
    this.adminRemarks,
    this.onboardingSubmittedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'phone': phone,
      'vehicleType': vehicleType,
      'vehicleNumber': vehicleNumber,
      'vehicleModel': vehicleModel,
      'licenseNumber': licenseNumber,
      'dob': dob,
      'emergencyContact': emergencyContact,
      'city': city,
      'aadhaarNumber': aadhaarNumber,
      'panNumber': panNumber,
      'rcDocumentUrl': rcDocumentUrl,
      'licenseDocumentUrl': licenseDocumentUrl,
      'bankAccountNumber': bankAccountNumber,
      'bankIfscCode': bankIfscCode,
      'bankAccountName': bankAccountName,
      'bankName': bankName,
      'status': status.toValue(),
      'isOnline': isOnline,
      'currentLat': currentLat,
      'currentLng': currentLng,
      'lastLocationUpdate': lastLocationUpdate?.toIso8601String(),
      'rating': rating,
      'totalDeliveries': totalDeliveries,
      'profilePhotoUrl': profilePhotoUrl,
      'adminRemarks': adminRemarks,
      'onboardingSubmittedAt': onboardingSubmittedAt?.toIso8601String(),
    };
  }

  factory RiderModel.fromJson(Map<String, dynamic> json) {
    return RiderModel(
      uid: json['uid'] as String,
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      vehicleType: json['vehicleType'] as String? ?? 'Bike',
      vehicleNumber: json['vehicleNumber'] as String? ?? '',
      vehicleModel: json['vehicleModel'] as String? ?? '',
      licenseNumber: json['licenseNumber'] as String? ?? '',
      dob: json['dob'] as String?,
      emergencyContact: json['emergencyContact'] as String?,
      city: json['city'] as String?,
      aadhaarNumber: json['aadhaarNumber'] as String?,
      panNumber: json['panNumber'] as String?,
      rcDocumentUrl: json['rcDocumentUrl'] as String?,
      licenseDocumentUrl: json['licenseDocumentUrl'] as String?,
      bankAccountNumber: json['bankAccountNumber'] as String?,
      bankIfscCode: json['bankIfscCode'] as String?,
      bankAccountName: json['bankAccountName'] as String?,
      bankName: json['bankName'] as String?,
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
      adminRemarks: json['adminRemarks'] as String?,
      onboardingSubmittedAt: json['onboardingSubmittedAt'] != null
          ? DateTime.parse(json['onboardingSubmittedAt'] as String)
          : null,
    );
  }
}
