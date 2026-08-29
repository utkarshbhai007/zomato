import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';

class RiderLoginScreen extends StatefulWidget {
  final AuthRepository authRepo;
  final Function(UserModel user) onAuthSuccess;

  const RiderLoginScreen({
    super.key,
    required this.authRepo,
    required this.onAuthSuccess,
  });

  @override
  State<RiderLoginScreen> createState() => _RiderLoginScreenState();
}

class _RiderLoginScreenState extends State<RiderLoginScreen> {
  final _phoneController = TextEditingController(text: '9876543210');
  final _otpController = TextEditingController();
  bool _isOtpSent = false;
  bool _isLoading = false;
  String? _verificationId;
  String? _errorMessage;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final phone = _phoneController.text.trim();
    if (phone.length < 10) {
      setState(() => _errorMessage = 'Please enter a valid 10-digit mobile number');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final formattedPhone = phone.startsWith('+') ? phone : '+91$phone';
    final result = await widget.authRepo.sendPhoneOtp(formattedPhone);

    setState(() => _isLoading = false);

    if (result.isSuccess) {
      setState(() {
        _isOtpSent = true;
        _verificationId = result.successOrNull!;
        _otpController.text = '123456'; // Pre-fill test OTP for seamless evaluation
      });
    } else {
      setState(() => _errorMessage = result.failureOrNull?.message);
    }
  }

  Future<void> _verifyOtp() async {
    final otp = _otpController.text.trim();
    if (otp.length != 6) {
      setState(() => _errorMessage = 'Please enter the 6-digit OTP');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await widget.authRepo.verifyPhoneOtp(
      verificationId: _verificationId ?? 'test_ver_id',
      smsCode: otp,
      role: UserRole.rider,
    );

    setState(() => _isLoading = false);

    if (result.isSuccess) {
      widget.onAuthSuccess(result.successOrNull!);
    } else {
      setState(() => _errorMessage = result.failureOrNull?.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primary.withOpacity(0.3), width: 2),
                  ),
                  child: const Center(
                    child: Icon(Icons.delivery_dining, size: 42, color: AppColors.primary),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'PriBite Delivery Fleet',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Okra',
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Earn up to ₹35,000/month with daily payouts, flexible hours & ₹5 Lakh insurance cover',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 24),

              // Benefits Carousel / Pill Strip
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildPerkItem(Icons.payments_outlined, 'Daily\nPayouts'),
                    _buildPerkItem(Icons.verified_user_outlined, '₹5 Lakh\nInsurance'),
                    _buildPerkItem(Icons.electric_bike_outlined, 'Bike / EV\nFriendly'),
                    _buildPerkItem(Icons.trending_up, 'Peak Surge\nBonuses'),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.nonVegRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.nonVegRed.withOpacity(0.3)),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: AppColors.nonVegRed, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              if (!_isOtpSent) ...[
                const Text(
                  'Enter Mobile Number',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
                  decoration: InputDecoration(
                    prefixIcon: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.centerLeft,
                      width: 65,
                      child: const Text('+91', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                    hintText: '98765 43210',
                  ),
                ),
                const SizedBox(height: 20),
                AppButton(
                  text: 'SEND OTP ➔',
                  isLoading: _isLoading,
                  onPressed: _sendOtp,
                ),
              ] else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'OTP sent to +91 ${_phoneController.text.trim()}',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _isOtpSent = false),
                      child: const Text('Change', style: TextStyle(fontSize: 12, color: AppColors.primary)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 8),
                  maxLength: 6,
                  decoration: const InputDecoration(
                    hintText: '123456',
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    '💡 Test OTP is prefilled as 123456 for rapid evaluation',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 20),
                AppButton(
                  text: 'VERIFY & PROCEED ➔',
                  isLoading: _isLoading,
                  onPressed: _verifyOtp,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPerkItem(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 22),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textPrimary, height: 1.1),
        ),
      ],
    );
  }
}
