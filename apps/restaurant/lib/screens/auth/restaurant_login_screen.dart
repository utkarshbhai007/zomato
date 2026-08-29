import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';

class RestaurantLoginScreen extends StatefulWidget {
  final AuthRepository authRepo;
  final Function(UserModel user) onLoginSuccess;

  const RestaurantLoginScreen({
    super.key,
    required this.authRepo,
    required this.onLoginSuccess,
  });

  @override
  State<RestaurantLoginScreen> createState() => _RestaurantLoginScreenState();
}

class _RestaurantLoginScreenState extends State<RestaurantLoginScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  bool _isSigningUp = false;
  bool _isLoading = false;
  bool _otpSent = false;
  String? _verificationId;
  int _resendTimer = 30;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleSendOtp() async {
    final rawPhone = _phoneController.text.trim();
    final fullPhone = '+91$rawPhone';
    if (!Validators.isValidPhone(fullPhone) || rawPhone.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid 10-digit mobile number')),
      );
      return;
    }

    setState(() => _isLoading = true);
    final result = await widget.authRepo.sendPhoneOtp(fullPhone);

    setState(() => _isLoading = false);

    if (result.isSuccess) {
      setState(() {
        _otpSent = true;
        _verificationId = result.successOrNull;
      });
      _showOtpBottomSheet(fullPhone);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.failureOrNull?.message ?? 'Failed to send OTP')),
      );
    }
  }

  void _showOtpBottomSheet(String fullPhone) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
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
            children: [
              const Text('Enter 6-Digit Partner OTP', style: AppTypography.titleMedium),
              const SizedBox(height: 6),
              Text(
                'We sent a verification code to $fullPhone\n(Use test OTP: 123456)',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, letterSpacing: 8, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  counterText: '',
                  hintText: '123456',
                  hintStyle: TextStyle(color: Colors.grey.shade300, letterSpacing: 8),
                ),
              ),
              const SizedBox(height: 20),
              AppButton(
                text: 'VERIFY & CONTINUE',
                isLoading: _isLoading,
                onPressed: () async {
                  final code = _otpController.text.trim();
                  if (code.length != 6) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please enter a 6-digit OTP')),
                    );
                    return;
                  }

                  setSheetState(() => _isLoading = true);
                  final res = await widget.authRepo.verifyPhoneOtp(
                    verificationId: _verificationId ?? 'test_ver_id',
                    smsCode: code,
                    role: UserRole.restaurantOwner,
                  );
                  setSheetState(() => _isLoading = false);

                  if (res.isSuccess) {
                    Navigator.pop(ctx);
                    widget.onLoginSuccess(res.successOrNull!);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(res.failureOrNull?.message ?? 'Invalid OTP code')),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleEmailAuth() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid email address')),
      );
      return;
    }

    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password must be at least 6 characters')),
      );
      return;
    }

    setState(() => _isLoading = true);

    Result<UserModel, AppException> result;
    if (_isSigningUp) {
      final name = _nameController.text.trim();
      result = await widget.authRepo.signUpWithEmailPassword(
        email: email,
        password: password,
        name: name.isNotEmpty ? name : 'Restaurant Partner',
        role: UserRole.restaurantOwner,
      );
    } else {
      result = await widget.authRepo.signInWithEmailPassword(
        email: email,
        password: password,
      );
    }

    setState(() => _isLoading = false);

    if (result.isSuccess) {
      widget.onLoginSuccess(result.successOrNull!);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.failureOrNull?.message ?? 'Authentication failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              // Partner Branding Header
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: const Icon(Icons.storefront, color: Colors.white, size: 40),
                ),
              ),
              const SizedBox(height: 16),
              const Center(
                child: Text(
                  'PriBite Restaurant Partner',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
              ),
              const SizedBox(height: 4),
              const Center(
                child: Text(
                  'Manage orders, menu, promotions & earnings in real-time',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 24),

              // Partner Benefits Card
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.verified, color: AppColors.primary, size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Standard 15% Platform Commission • Direct Weekly Bank Payouts',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Auth Card
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    TabBar(
                      controller: _tabController,
                      labelColor: AppColors.primary,
                      unselectedLabelColor: AppColors.textSecondary,
                      indicatorColor: AppColors.primary,
                      tabs: const [
                        Tab(text: 'Phone OTP'),
                        Tab(text: 'Email Login'),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: SizedBox(
                        height: 250,
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            // Tab 1: Phone OTP
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _phoneController,
                                  keyboardType: TextInputType.phone,
                                  maxLength: 10,
                                  decoration: InputDecoration(
                                    labelText: 'Mobile Number',
                                    hintText: '9876543210',
                                    prefixIcon: const Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                      child: Text('+91', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                    ),
                                    counterText: '',
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                AppButton(
                                  text: 'SEND VERIFICATION OTP',
                                  isLoading: _isLoading,
                                  onPressed: _handleSendOtp,
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Test Partner Phone: 9876543210 (OTP: 123456)',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                ),
                              ],
                            ),

                            // Tab 2: Email Auth
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (_isSigningUp) ...[
                                  TextField(
                                    controller: _nameController,
                                    decoration: const InputDecoration(
                                      labelText: 'Owner / Manager Name',
                                      prefixIcon: Icon(Icons.person_outline),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                ],
                                TextField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  decoration: const InputDecoration(
                                    labelText: 'Partner Email',
                                    prefixIcon: Icon(Icons.email_outlined),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                TextField(
                                  controller: _passwordController,
                                  obscureText: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Password',
                                    prefixIcon: Icon(Icons.lock_outline),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                AppButton(
                                  text: _isSigningUp ? 'CREATE PARTNER ACCOUNT' : 'LOGIN TO PORTAL',
                                  isLoading: _isLoading,
                                  onPressed: _handleEmailAuth,
                                ),
                                const SizedBox(height: 8),
                                Center(
                                  child: TextButton(
                                    onPressed: () => setState(() => _isSigningUp = !_isSigningUp),
                                    child: Text(
                                      _isSigningUp ? 'Already have an account? Sign In' : 'New Partner? Create Account',
                                      style: const TextStyle(fontSize: 12, color: AppColors.primary),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Center(
                child: Text(
                  'By signing in, you agree to PriBite Partner Terms & Merchant Guidelines.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
