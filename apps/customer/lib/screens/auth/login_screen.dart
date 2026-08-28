import 'dart:async';
import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';
import 'terms_privacy_dialog.dart';

class LoginScreen extends StatefulWidget {
  final AuthRepository authRepo;
  final Function(UserModel user, bool isNewUser) onLoginSuccess;

  const LoginScreen({
    super.key,
    required this.authRepo,
    required this.onLoginSuccess,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  int _authModeIndex = 0; // 0 = Phone OTP, 1 = Email/Password
  bool _isSignUp = false;

  // Phone controllers
  final TextEditingController _phoneController = TextEditingController();
  bool _agreedToTerms = true;
  bool _isLoading = false;

  // Email controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _phoneController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _sendPhoneOtp() async {
    final phone = _phoneController.text.trim();
    if (phone.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid 10-digit mobile number.')),
      );
      return;
    }
    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please agree to Terms of Service & Privacy Policy.')),
      );
      return;
    }

    setState(() => _isLoading = true);
    final fullPhone = '+91$phone';
    final res = await widget.authRepo.sendPhoneOtp(fullPhone);
    setState(() => _isLoading = false);

    if (res.isSuccess) {
      _showOtpModal(res.successOrNull!, fullPhone);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.failureOrNull?.message ?? 'Failed to send OTP.')),
      );
    }
  }

  void _showOtpModal(String verificationId, String phone) {
    final otpController = TextEditingController(text: '123456');
    int countdown = 30;
    Timer? timer;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          timer ??= Timer.periodic(const Duration(seconds: 1), (t) {
            if (countdown > 0) {
              setModalState(() => countdown--);
            } else {
              t.cancel();
            }
          });

          return Container(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              top: 24,
              left: 24,
              right: 24,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Verify Mobile Number', style: AppTypography.titleLarge),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        timer?.cancel();
                        Navigator.pop(ctx);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Enter the 6-digit OTP sent to $phone', style: AppTypography.bodySmall),
                const SizedBox(height: 20),

                // OTP PIN Field
                TextField(
                  controller: otpController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 8),
                  maxLength: 6,
                  decoration: const InputDecoration(
                    hintText: '••••••',
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 12),

                // Resend Timer
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      countdown > 0 ? 'Resend code in ${countdown}s' : 'Didn\'t receive code?',
                      style: TextStyle(color: countdown > 0 ? Colors.grey : AppColors.primary, fontSize: 13),
                    ),
                    if (countdown == 0)
                      TextButton(
                        onPressed: () {
                          setModalState(() => countdown = 30);
                          widget.authRepo.sendPhoneOtp(phone);
                        },
                        child: const Text('RESEND OTP', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                  ],
                ),
                const SizedBox(height: 20),

                AppButton(
                  text: 'VERIFY & CONTINUE',
                  onPressed: () async {
                    timer?.cancel();
                    Navigator.pop(ctx);
                    setState(() => _isLoading = true);

                    final verifyRes = await widget.authRepo.verifyPhoneOtp(
                      verificationId: verificationId,
                      smsCode: otpController.text.trim(),
                      role: UserRole.customer,
                    );
                    setState(() => _isLoading = false);

                    if (verifyRes.isSuccess) {
                      final user = verifyRes.successOrNull!;
                      final isNewUser = user.name == 'Foodie Explorer';
                      widget.onLoginSuccess(user, isNewUser);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(verifyRes.failureOrNull?.message ?? 'Invalid OTP code.')),
                      );
                    }
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _submitEmailAuth() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (_isSignUp && _nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter your full name.')));
      return;
    }
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter email and password.')));
      return;
    }

    setState(() => _isLoading = true);
    final res = _isSignUp
        ? await widget.authRepo.signUpWithEmailPassword(
            email: email,
            password: password,
            name: _nameController.text.trim(),
            role: UserRole.customer,
          )
        : await widget.authRepo.signInWithEmailPassword(email: email, password: password);

    setState(() => _isLoading = false);

    if (res.isSuccess) {
      widget.onLoginSuccess(res.successOrNull!, _isSignUp);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.failureOrNull?.message ?? 'Authentication failed.')),
      );
    }
  }

  void _socialLogin(bool isGoogle) async {
    setState(() => _isLoading = true);
    final res = isGoogle
        ? await widget.authRepo.signInWithGoogle(role: UserRole.customer)
        : await widget.authRepo.signInWithApple(role: UserRole.customer);
    setState(() => _isLoading = false);

    if (res.isSuccess) {
      widget.onLoginSuccess(res.successOrNull!, false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              // Brand Logo & Title
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.fastfood, color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'zomato',
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text('India\'s #1 Food Delivery App', style: AppTypography.displayLarge),
              const SizedBox(height: 6),
              const Text('Log in or sign up to explore delicious food near you.', style: AppTypography.bodyMedium),
              const SizedBox(height: 24),

              // Mode Switcher (Phone OTP vs Email)
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _authModeIndex = 0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _authModeIndex == 0 ? Colors.white : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: _authModeIndex == 0
                                ? [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 4, offset: const Offset(0, 2))]
                                : null,
                          ),
                          child: Text(
                            'Phone OTP',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _authModeIndex == 0 ? AppColors.primary : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _authModeIndex = 1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _authModeIndex == 1 ? Colors.white : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: _authModeIndex == 1
                                ? [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 4, offset: const Offset(0, 2))]
                                : null,
                          ),
                          child: Text(
                            'Email Login',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _authModeIndex == 1 ? AppColors.primary : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Tab 0: Phone OTP
              if (_authModeIndex == 0) ...[
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Text('🇮🇳 +91', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        decoration: const InputDecoration(
                          hintText: 'Enter 10-digit mobile number',
                          counterText: '',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Terms Checkbox
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Checkbox(
                      value: _agreedToTerms,
                      activeColor: AppColors.primary,
                      onChanged: (v) => setState(() => _agreedToTerms = v ?? true),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => TermsPrivacyDialog.show(
                          context,
                          onAccept: () => setState(() => _agreedToTerms = true),
                        ),
                        child: const Text.rich(
                          TextSpan(
                            text: 'By continuing, I agree to the ',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            children: [
                              TextSpan(
                                text: 'Terms of Service',
                                style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                              ),
                              TextSpan(text: ' & '),
                              TextSpan(
                                text: 'Privacy Policy',
                                style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                AppButton(
                  text: 'CONTINUE WITH OTP',
                  isLoading: _isLoading,
                  onPressed: _sendPhoneOtp,
                ),
              ]

              // Tab 1: Email / Password
              else ...[
                if (_isSignUp) ...[
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Full Name *', hintText: 'Rahul Sharma'),
                  ),
                  const SizedBox(height: 14),
                ],
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email Address *', hintText: 'rahul@example.com'),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password *',
                    hintText: '••••••••',
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                AppButton(
                  text: _isSignUp ? 'CREATE ACCOUNT' : 'LOG IN WITH EMAIL',
                  isLoading: _isLoading,
                  onPressed: _submitEmailAuth,
                ),
                const SizedBox(height: 12),

                Center(
                  child: TextButton(
                    onPressed: () => setState(() => _isSignUp = !_isSignUp),
                    child: Text(
                      _isSignUp ? 'Already have an account? Log In' : 'New to Zomato? Create Account',
                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 28),
              const Row(
                children: [
                  Expanded(child: Divider()),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('OR SIGN IN WITH', style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                  Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: 20),

              // Social Sign In Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.g_mobiledata, size: 28, color: Colors.red),
                      label: const Text('Google', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () => _socialLogin(true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.apple, size: 24, color: Colors.black),
                      label: const Text('Apple', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () => _socialLogin(false),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
