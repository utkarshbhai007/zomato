import 'package:core/core.dart';

class RestaurantModel {
  final String id;
  final String ownerId;
  final String name;
  final String description;
  final List<String> cuisines;
  final double lat;
  final double lng;
  final String address;
  final RestaurantStatus status;
  final String openingTime; // e.g. "09:00"
  final String closingTime; // e.g. "22:30"
  final double rating;
  final int reviewCount;
  final double commissionRate; // e.g. 0.15 for 15%
  final String? logoUrl;
  final String? bannerUrl;
  final String fssaiLicense;
  final String? gstNumber;
  final String? contactPhone;
  final String? ownerEmail;
  final String? bankAccountNumber;
  final String? bankIfscCode;
  final String? bankAccountName;
  final String? fssaiDocumentUrl;
  final String? gstDocumentUrl;
  final List<String> holidays;
  final String? adminRemarks;

  const RestaurantModel({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.description,
    required this.cuisines,
    required this.lat,
    required this.lng,
    required this.address,
    required this.status,
    required this.openingTime,
    required this.closingTime,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.commissionRate = 0.15,
    this.logoUrl,
    this.bannerUrl,
    required this.fssaiLicense,
    this.gstNumber,
    this.contactPhone,
    this.ownerEmail,
    this.bankAccountNumber,
    this.bankIfscCode,
    this.bankAccountName,
    this.fssaiDocumentUrl,
    this.gstDocumentUrl,
    this.holidays = const [],
    this.adminRemarks,
  });

  bool get isOpen {
    if (status != RestaurantStatus.approved) return false;
    final now = DateTime.now();
    final nowMinutes = now.hour * 60 + now.minute;
    final openParts = openingTime.split(':');
    final closeParts = closingTime.split(':');
    if (openParts.length != 2 || closeParts.length != 2) return true;
    final openMinutes = int.parse(openParts[0]) * 60 + int.parse(openParts[1]);
    final closeMinutes = int.parse(closeParts[0]) * 60 + int.parse(closeParts[1]);

    if (closeMinutes >= openMinutes) {
      return nowMinutes >= openMinutes && nowMinutes <= closeMinutes;
    } else {
      // Overnight span
      return nowMinutes >= openMinutes || nowMinutes <= closeMinutes;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ownerId': ownerId,
      'name': name,
      'description': description,
      'cuisines': cuisines,
      'lat': lat,
      'lng': lng,
      'address': address,
      'status': status.toValue(),
      'openingTime': openingTime,
      'closingTime': closingTime,
      'rating': rating,
      'reviewCount': reviewCount,
      'commissionRate': commissionRate,
      'logoUrl': logoUrl,
      'bannerUrl': bannerUrl,
      'fssaiLicense': fssaiLicense,
      'gstNumber': gstNumber,
      'contactPhone': contactPhone,
      'ownerEmail': ownerEmail,
      'bankAccountNumber': bankAccountNumber,
      'bankIfscCode': bankIfscCode,
      'bankAccountName': bankAccountName,
      'fssaiDocumentUrl': fssaiDocumentUrl,
      'gstDocumentUrl': gstDocumentUrl,
      'holidays': holidays,
      'adminRemarks': adminRemarks,
    };
  }

  factory RestaurantModel.fromJson(Map<String, dynamic> json) {
    return RestaurantModel(
      id: json['id'] as String,
      ownerId: json['ownerId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      cuisines: (json['cuisines'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      lat: (json['lat'] as num?)?.toDouble() ?? 12.9716,
      lng: (json['lng'] as num?)?.toDouble() ?? 77.5946,
      address: json['address'] as String? ?? '',
      status: RestaurantStatus.fromValue(json['status'] as String? ?? 'pending'),
      openingTime: json['openingTime'] as String? ?? '08:00',
      closingTime: json['closingTime'] as String? ?? '22:00',
      rating: (json['rating'] as num? ?? 0.0).toDouble(),
      reviewCount: (json['reviewCount'] as num? ?? 0).toInt(),
      commissionRate: (json['commissionRate'] as num? ?? 0.15).toDouble(),
      logoUrl: json['logoUrl'] as String?,
      bannerUrl: json['bannerUrl'] as String?,
      fssaiLicense: json['fssaiLicense'] as String? ?? '',
      gstNumber: json['gstNumber'] as String?,
      contactPhone: json['contactPhone'] as String?,
      ownerEmail: json['ownerEmail'] as String?,
      bankAccountNumber: json['bankAccountNumber'] as String?,
      bankIfscCode: json['bankIfscCode'] as String?,
      bankAccountName: json['bankAccountName'] as String?,
      fssaiDocumentUrl: json['fssaiDocumentUrl'] as String?,
      gstDocumentUrl: json['gstDocumentUrl'] as String?,
      holidays: (json['holidays'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      adminRemarks: json['adminRemarks'] as String?,
    );
  }
}
