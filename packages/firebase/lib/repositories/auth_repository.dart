import 'dart:async';
import 'package:core/core.dart';
import 'package:models/models.dart';

abstract class AuthRepository {
  Stream<UserModel?> get currentUserStream;
  UserModel? get currentUser;

  Future<Result<String, AppException>> sendPhoneOtp(String phoneNumber);
  Future<Result<UserModel, AppException>> verifyPhoneOtp({
    required String verificationId,
    required String smsCode,
    required UserRole role,
  });
  Future<Result<void, AppException>> updateProfile(UserModel user);
  Future<void> signOut();
}

class MockAuthRepository implements AuthRepository {
  UserModel? _currentUser;
  final StreamController<UserModel?> _controller = StreamController<UserModel?>.broadcast();

  MockAuthRepository([this._currentUser]) {
    _controller.add(_currentUser);
  }

  @override
  Stream<UserModel?> get currentUserStream => _controller.stream;

  @override
  UserModel? get currentUser => _currentUser;

  @override
  Future<Result<String, AppException>> sendPhoneOtp(String phoneNumber) async {
    if (!Validators.isValidPhone(phoneNumber)) {
      return const Failure(ValidationException('Invalid phone number format.'));
    }
    return const Success('mock_verification_id_123456');
  }

  @override
  Future<Result<UserModel, AppException>> verifyPhoneOtp({
    required String verificationId,
    required String smsCode,
    required UserRole role,
  }) async {
    if (smsCode != '123456' && smsCode.length != 6) {
      return const Failure(AuthException('Invalid OTP code. Use 123456 for testing.'));
    }

    final mockUser = UserModel(
      uid: 'user_${DateFormatter.formatDate(DateTime.now()).replaceAll(' ', '_')}',
      role: role,
      name: 'Demo User',
      phone: '+919876543210',
      email: 'demo@fooddelivery.com',
      createdAt: DateTime.now(),
    );

    _currentUser = mockUser;
    _controller.add(_currentUser);
    return Success(mockUser);
  }

  @override
  Future<Result<void, AppException>> updateProfile(UserModel user) async {
    _currentUser = user;
    _controller.add(_currentUser);
    return const Success(null);
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _controller.add(null);
  }
}
