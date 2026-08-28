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

  Future<Result<UserModel, AppException>> signInWithEmailPassword({
    required String email,
    required String password,
  });

  Future<Result<UserModel, AppException>> signUpWithEmailPassword({
    required String email,
    required String password,
    required String name,
    required UserRole role,
  });

  Future<Result<UserModel, AppException>> signInWithGoogle({required UserRole role});
  Future<Result<UserModel, AppException>> signInWithApple({required UserRole role});

  Future<Result<void, AppException>> updateProfile(UserModel user);
  Future<Result<void, AppException>> saveConsent({
    required String uid,
    required bool termsAccepted,
    required bool privacyAccepted,
  });

  Future<Result<void, AppException>> deleteAccount(String uid, {String? reason});
  Future<Result<UserModel?, AppException>> restoreSession();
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
      return const Failure(ValidationException('Invalid phone number format. Enter 10-digit number.'));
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
      uid: 'user_phone_${DateTime.now().millisecondsSinceEpoch}',
      role: role,
      name: _currentUser?.name.isNotEmpty == true ? _currentUser!.name : 'Foodie Explorer',
      phone: '+919876543210',
      email: _currentUser?.email ?? 'customer@zomatofood.com',
      createdAt: DateTime.now(),
    );

    _currentUser = mockUser;
    _controller.add(_currentUser);
    return Success(mockUser);
  }

  @override
  Future<Result<UserModel, AppException>> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    if (!Validators.isValidEmail(email)) {
      return const Failure(ValidationException('Please enter a valid email address.'));
    }
    if (password.length < 6) {
      return const Failure(ValidationException('Password must be at least 6 characters.'));
    }

    final user = UserModel(
      uid: 'user_email_${email.split('@')[0]}',
      role: UserRole.customer,
      name: email.split('@')[0].toUpperCase(),
      phone: '+919876543210',
      email: email,
      createdAt: DateTime.now(),
    );

    _currentUser = user;
    _controller.add(_currentUser);
    return Success(user);
  }

  @override
  Future<Result<UserModel, AppException>> signUpWithEmailPassword({
    required String email,
    required String password,
    required String name,
    required UserRole role,
  }) async {
    if (name.trim().isEmpty) {
      return const Failure(ValidationException('Please enter your full name.'));
    }
    if (!Validators.isValidEmail(email)) {
      return const Failure(ValidationException('Please enter a valid email address.'));
    }
    if (password.length < 6) {
      return const Failure(ValidationException('Password must be at least 6 characters.'));
    }

    final user = UserModel(
      uid: 'user_new_${DateTime.now().millisecondsSinceEpoch}',
      role: role,
      name: name.trim(),
      phone: '+919876543210',
      email: email.trim(),
      createdAt: DateTime.now(),
    );

    _currentUser = user;
    _controller.add(_currentUser);
    return Success(user);
  }

  @override
  Future<Result<UserModel, AppException>> signInWithGoogle({required UserRole role}) async {
    final user = UserModel(
      uid: 'user_google_${DateTime.now().millisecondsSinceEpoch}',
      role: role,
      name: 'Google Foodie',
      phone: '+919876543210',
      email: 'google.user@gmail.com',
      profilePhotoUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
      createdAt: DateTime.now(),
    );

    _currentUser = user;
    _controller.add(_currentUser);
    return Success(user);
  }

  @override
  Future<Result<UserModel, AppException>> signInWithApple({required UserRole role}) async {
    final user = UserModel(
      uid: 'user_apple_${DateTime.now().millisecondsSinceEpoch}',
      role: role,
      name: 'Apple User',
      phone: '+919876543210',
      email: 'apple.user@icloud.com',
      createdAt: DateTime.now(),
    );

    _currentUser = user;
    _controller.add(_currentUser);
    return Success(user);
  }

  @override
  Future<Result<void, AppException>> updateProfile(UserModel user) async {
    _currentUser = user;
    _controller.add(_currentUser);
    return const Success(null);
  }

  @override
  Future<Result<void, AppException>> saveConsent({
    required String uid,
    required bool termsAccepted,
    required bool privacyAccepted,
  }) async {
    return const Success(null);
  }

  @override
  Future<Result<void, AppException>> deleteAccount(String uid, {String? reason}) async {
    _currentUser = null;
    _controller.add(null);
    return const Success(null);
  }

  @override
  Future<Result<UserModel?, AppException>> restoreSession() async {
    return Success(_currentUser);
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _controller.add(null);
  }
}
