import 'dart:async';
import 'package:core/core.dart';
import 'package:models/models.dart';

abstract class RiderRepository {
  Future<Result<RiderModel?, AppException>> getRiderProfile(String uid);
  Future<Result<RiderModel, AppException>> submitRiderOnboarding(RiderModel rider);
  Future<Result<void, AppException>> updateRiderStatus(String uid, RiderStatus newStatus, {String? adminRemarks});
  Future<Result<void, AppException>> toggleOnlineStatus(String uid, bool isOnline);
  Future<Result<void, AppException>> updateRiderLocation(String uid, double lat, double lng);
  Stream<RiderModel?> streamRiderProfile(String uid);
}

class MockRiderRepository implements RiderRepository {
  static final MockRiderRepository _instance = MockRiderRepository._internal();
  factory MockRiderRepository() => _instance;

  final Map<String, RiderModel> _riders = {
    'rider_1': const RiderModel(
      uid: 'rider_1',
      name: 'Rajesh Kumar',
      phone: '+919876543210',
      vehicleType: 'Bike',
      vehicleNumber: 'KA-05-EJ-1234',
      vehicleModel: 'Hero Splendor Plus',
      licenseNumber: 'KA0520180012345',
      dob: '1995-08-15',
      emergencyContact: '+919876543211',
      city: 'Bengaluru - Central',
      aadhaarNumber: '1234 5678 9012',
      panNumber: 'ABCDE1234F',
      bankAccountNumber: '918273645019',
      bankIfscCode: 'HDFC0001234',
      bankAccountName: 'Rajesh Kumar',
      bankName: 'HDFC Bank',
      status: RiderStatus.approved,
      isOnline: true,
      currentLat: 12.9716,
      currentLng: 77.5946,
      rating: 4.85,
      totalDeliveries: 450,
      profilePhotoUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb',
    ),
  };

  final _riderStreamController = StreamController<RiderModel?>.broadcast();

  MockRiderRepository._internal();

  @override
  Future<Result<RiderModel?, AppException>> getRiderProfile(String uid) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return Success(_riders[uid]);
  }

  @override
  Future<Result<RiderModel, AppException>> submitRiderOnboarding(RiderModel rider) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _riders[rider.uid] = rider;
    _riderStreamController.add(rider);
    return Success(rider);
  }

  @override
  Future<Result<void, AppException>> updateRiderStatus(String uid, RiderStatus newStatus, {String? adminRemarks}) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final existing = _riders[uid];
    if (existing == null) {
      return Failure(const NotFoundException('Rider profile not found.'));
    }
    final updated = RiderModel(
      uid: existing.uid,
      name: existing.name,
      phone: existing.phone,
      vehicleType: existing.vehicleType,
      vehicleNumber: existing.vehicleNumber,
      vehicleModel: existing.vehicleModel,
      licenseNumber: existing.licenseNumber,
      dob: existing.dob,
      emergencyContact: existing.emergencyContact,
      city: existing.city,
      aadhaarNumber: existing.aadhaarNumber,
      panNumber: existing.panNumber,
      rcDocumentUrl: existing.rcDocumentUrl,
      licenseDocumentUrl: existing.licenseDocumentUrl,
      bankAccountNumber: existing.bankAccountNumber,
      bankIfscCode: existing.bankIfscCode,
      bankAccountName: existing.bankAccountName,
      bankName: existing.bankName,
      status: newStatus,
      isOnline: newStatus == RiderStatus.approved ? existing.isOnline : false,
      currentLat: existing.currentLat,
      currentLng: existing.currentLng,
      lastLocationUpdate: existing.lastLocationUpdate,
      rating: existing.rating,
      totalDeliveries: existing.totalDeliveries,
      profilePhotoUrl: existing.profilePhotoUrl,
      adminRemarks: adminRemarks ?? existing.adminRemarks,
      onboardingSubmittedAt: existing.onboardingSubmittedAt,
    );
    _riders[uid] = updated;
    _riderStreamController.add(updated);
    return const Success(null);
  }

  @override
  Future<Result<void, AppException>> toggleOnlineStatus(String uid, bool isOnline) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final existing = _riders[uid];
    if (existing == null) {
      return Failure(const NotFoundException('Rider profile not found.'));
    }
    final updated = RiderModel(
      uid: existing.uid,
      name: existing.name,
      phone: existing.phone,
      vehicleType: existing.vehicleType,
      vehicleNumber: existing.vehicleNumber,
      vehicleModel: existing.vehicleModel,
      licenseNumber: existing.licenseNumber,
      dob: existing.dob,
      emergencyContact: existing.emergencyContact,
      city: existing.city,
      aadhaarNumber: existing.aadhaarNumber,
      panNumber: existing.panNumber,
      rcDocumentUrl: existing.rcDocumentUrl,
      licenseDocumentUrl: existing.licenseDocumentUrl,
      bankAccountNumber: existing.bankAccountNumber,
      bankIfscCode: existing.bankIfscCode,
      bankAccountName: existing.bankAccountName,
      bankName: existing.bankName,
      status: existing.status,
      isOnline: isOnline,
      currentLat: existing.currentLat,
      currentLng: existing.currentLng,
      lastLocationUpdate: DateTime.now(),
      rating: existing.rating,
      totalDeliveries: existing.totalDeliveries,
      profilePhotoUrl: existing.profilePhotoUrl,
      adminRemarks: existing.adminRemarks,
      onboardingSubmittedAt: existing.onboardingSubmittedAt,
    );
    _riders[uid] = updated;
    _riderStreamController.add(updated);
    return const Success(null);
  }

  @override
  Future<Result<void, AppException>> updateRiderLocation(String uid, double lat, double lng) async {
    final existing = _riders[uid];
    if (existing == null) {
      return Failure(const NotFoundException('Rider profile not found.'));
    }
    final updated = RiderModel(
      uid: existing.uid,
      name: existing.name,
      phone: existing.phone,
      vehicleType: existing.vehicleType,
      vehicleNumber: existing.vehicleNumber,
      vehicleModel: existing.vehicleModel,
      licenseNumber: existing.licenseNumber,
      dob: existing.dob,
      emergencyContact: existing.emergencyContact,
      city: existing.city,
      aadhaarNumber: existing.aadhaarNumber,
      panNumber: existing.panNumber,
      rcDocumentUrl: existing.rcDocumentUrl,
      licenseDocumentUrl: existing.licenseDocumentUrl,
      bankAccountNumber: existing.bankAccountNumber,
      bankIfscCode: existing.bankIfscCode,
      bankAccountName: existing.bankAccountName,
      bankName: existing.bankName,
      status: existing.status,
      isOnline: existing.isOnline,
      currentLat: lat,
      currentLng: lng,
      lastLocationUpdate: DateTime.now(),
      rating: existing.rating,
      totalDeliveries: existing.totalDeliveries,
      profilePhotoUrl: existing.profilePhotoUrl,
      adminRemarks: existing.adminRemarks,
      onboardingSubmittedAt: existing.onboardingSubmittedAt,
    );
    _riders[uid] = updated;
    _riderStreamController.add(updated);
    return const Success(null);
  }

  @override
  Stream<RiderModel?> streamRiderProfile(String uid) {
    return _riderStreamController.stream.where((r) => r?.uid == uid);
  }
}
