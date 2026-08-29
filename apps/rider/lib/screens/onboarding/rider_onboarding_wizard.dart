import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';

class RiderOnboardingWizard extends StatefulWidget {
  final UserModel user;
  final RiderRepository riderRepo;
  final Function(RiderModel submittedRider) onSubmitted;
  final RiderModel? initialRiderData; // When editing / resubmitting

  const RiderOnboardingWizard({
    super.key,
    required this.user,
    required this.riderRepo,
    required this.onSubmitted,
    this.initialRiderData,
  });

  @override
  State<RiderOnboardingWizard> createState() => _RiderOnboardingWizardState();
}

class _RiderOnboardingWizardState extends State<RiderOnboardingWizard> {
  int _currentStep = 0;
  bool _isLoading = false;
  String? _errorMessage;

  // Step 1: Personal
  late final TextEditingController _nameController;
  late final TextEditingController _dobController;
  late final TextEditingController _emergencyPhoneController;
  String _selectedCity = 'Bengaluru - Central & Indiranagar';
  String _selectedAvatarEmoji = '🚴';

  // Step 2: Vehicle
  String _vehicleType = 'Bike';
  late final TextEditingController _vehicleNumberController;
  late final TextEditingController _vehicleModelController;
  bool _rcUploaded = true;

  // Step 3: Driving License & Identity
  late final TextEditingController _licenseNumberController;
  late final TextEditingController _aadhaarNumberController;
  late final TextEditingController _panNumberController;
  bool _dlUploaded = true;

  // Step 4: Bank Details
  late final TextEditingController _bankAccountController;
  late final TextEditingController _bankIfscController;
  late final TextEditingController _bankNameController;
  late final TextEditingController _accountHolderController;

  // Step 5: Terms
  bool _agreedToTerms = false;

  final List<String> _cities = [
    'Bengaluru - Central & Indiranagar',
    'Bengaluru - Koramangala & HSR',
    'Bengaluru - Whitefield & Marathahalli',
    'Mumbai - South & Bandra',
    'Delhi NCR - Gurgaon & South Delhi',
    'Hyderabad - Madhapur & Gachibowli',
  ];

  @override
  void initState() {
    super.initState();
    final init = widget.initialRiderData;
    _nameController = TextEditingController(text: init?.name ?? widget.user.name ?? 'Rajesh Kumar');
    _dobController = TextEditingController(text: init?.dob ?? '1995-08-15');
    _emergencyPhoneController = TextEditingController(text: init?.emergencyContact ?? '+919876543211');
    if (init?.city != null && _cities.contains(init!.city)) {
      _selectedCity = init.city!;
    }

    _vehicleType = init?.vehicleType ?? 'Bike';
    _vehicleNumberController = TextEditingController(text: init?.vehicleNumber ?? 'KA-05-EJ-1234');
    _vehicleModelController = TextEditingController(text: init?.vehicleModel.isNotEmpty == true ? init!.vehicleModel : 'Hero Splendor Plus');

    _licenseNumberController = TextEditingController(text: init?.licenseNumber ?? 'KA0520180012345');
    _aadhaarNumberController = TextEditingController(text: init?.aadhaarNumber ?? '1234 5678 9012');
    _panNumberController = TextEditingController(text: init?.panNumber ?? 'ABCDE1234F');

    _bankAccountController = TextEditingController(text: init?.bankAccountNumber ?? '918273645019');
    _bankIfscController = TextEditingController(text: init?.bankIfscCode ?? 'HDFC0001234');
    _bankNameController = TextEditingController(text: init?.bankName ?? 'HDFC Bank');
    _accountHolderController = TextEditingController(text: init?.bankAccountName ?? widget.user.name ?? 'Rajesh Kumar');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dobController.dispose();
    _emergencyPhoneController.dispose();
    _vehicleNumberController.dispose();
    _vehicleModelController.dispose();
    _licenseNumberController.dispose();
    _aadhaarNumberController.dispose();
    _panNumberController.dispose();
    _bankAccountController.dispose();
    _bankIfscController.dispose();
    _bankNameController.dispose();
    _accountHolderController.dispose();
    super.dispose();
  }

  bool _validateCurrentStep() {
    setState(() => _errorMessage = null);
    switch (_currentStep) {
      case 0:
        if (_nameController.text.trim().isEmpty) {
          setState(() => _errorMessage = 'Please enter your full legal name');
          return false;
        }
        if (_dobController.text.trim().isEmpty) {
          setState(() => _errorMessage = 'Please enter your date of birth');
          return false;
        }
        return true;
      case 1:
        if (_vehicleNumberController.text.trim().isEmpty) {
          setState(() => _errorMessage = 'Please enter vehicle registration number');
          return false;
        }
        return true;
      case 2:
        if (_licenseNumberController.text.trim().isEmpty) {
          setState(() => _errorMessage = 'Please enter your 16-digit driving license number');
          return false;
        }
        if (_aadhaarNumberController.text.trim().isEmpty) {
          setState(() => _errorMessage = 'Please enter your 12-digit Aadhaar card number');
          return false;
        }
        return true;
      case 3:
        if (_bankAccountController.text.trim().isEmpty || _bankIfscController.text.trim().isEmpty) {
          setState(() => _errorMessage = 'Please complete your bank account and IFSC details');
          return false;
        }
        return true;
      case 4:
        if (!_agreedToTerms) {
          setState(() => _errorMessage = 'Please accept the Delivery Partner Agreement to proceed');
          return false;
        }
        return true;
      default:
        return true;
    }
  }

  Future<void> _submitApplication() async {
    if (!_validateCurrentStep()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final rider = RiderModel(
      uid: widget.user.uid,
      name: _nameController.text.trim(),
      phone: widget.user.phone,
      vehicleType: _vehicleType,
      vehicleNumber: _vehicleNumberController.text.trim(),
      vehicleModel: _vehicleModelController.text.trim(),
      licenseNumber: _licenseNumberController.text.trim(),
      dob: _dobController.text.trim(),
      emergencyContact: _emergencyPhoneController.text.trim(),
      city: _selectedCity,
      aadhaarNumber: _aadhaarNumberController.text.trim(),
      panNumber: _panNumberController.text.trim(),
      rcDocumentUrl: _rcUploaded ? 'https://pribite.com/docs/rc_${widget.user.uid}.jpg' : null,
      licenseDocumentUrl: _dlUploaded ? 'https://pribite.com/docs/dl_${widget.user.uid}.jpg' : null,
      bankAccountNumber: _bankAccountController.text.trim(),
      bankIfscCode: _bankIfscController.text.trim(),
      bankAccountName: _accountHolderController.text.trim(),
      bankName: _bankNameController.text.trim(),
      status: RiderStatus.pendingKyc,
      isOnline: false,
      currentLat: 12.9716,
      currentLng: 77.5946,
      rating: 5.0,
      totalDeliveries: 0,
      profilePhotoUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb',
      onboardingSubmittedAt: DateTime.now(),
    );

    final res = await widget.riderRepo.submitRiderOnboarding(rider);

    setState(() => _isLoading = false);

    if (res.isSuccess) {
      widget.onSubmitted(res.successOrNull!);
    } else {
      setState(() => _errorMessage = res.failureOrNull?.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Rider Partner Onboarding', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: Column(
        children: [
          // Step Progress Bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: List.generate(5, (index) {
                final isPassed = index < _currentStep;
                final isCurrent = index == _currentStep;
                return Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isPassed
                              ? AppColors.vegGreen
                              : (isCurrent ? AppColors.primary : Colors.grey.shade300),
                        ),
                        child: Center(
                          child: isPassed
                              ? const Icon(Icons.check, size: 14, color: Colors.white)
                              : Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: isCurrent ? Colors.white : Colors.grey.shade600,
                                  ),
                                ),
                        ),
                      ),
                      if (index < 4)
                        Expanded(
                          child: Container(
                            height: 2,
                            color: isPassed ? AppColors.vegGreen : Colors.grey.shade300,
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ),
          ),

          // Main Step Form Area
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
                        style: const TextStyle(color: AppColors.nonVegRed, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  if (_currentStep == 0) _buildPersonalStep(),
                  if (_currentStep == 1) _buildVehicleStep(),
                  if (_currentStep == 2) _buildLicenseStep(),
                  if (_currentStep == 3) _buildBankStep(),
                  if (_currentStep == 4) _buildSummaryStep(),
                ],
              ),
            ),
          ),

          // Bottom Action Navigation Bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -2)),
              ],
            ),
            child: Row(
              children: [
                if (_currentStep > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() => _currentStep--),
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                      child: const Text('BACK', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                if (_currentStep > 0) const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: AppButton(
                    text: _currentStep == 4 ? 'SUBMIT KYC APPLICATION ➔' : 'CONTINUE ➔',
                    isLoading: _isLoading,
                    onPressed: () {
                      if (_currentStep < 4) {
                        if (_validateCurrentStep()) {
                          setState(() => _currentStep++);
                        }
                      } else {
                        _submitApplication();
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalStep() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('STEP 1: PERSONAL DETAILS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textSecondary)),
            const SizedBox(height: 14),

            // Profile Avatar Picker
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: AppColors.primaryLight,
                    child: Text(_selectedAvatarEmoji, style: const TextStyle(fontSize: 34)),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 14),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Full Legal Name (as per Aadhaar / DL) *',
                prefixIcon: Icon(Icons.person_outline, size: 20),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _dobController,
              decoration: const InputDecoration(
                labelText: 'Date of Birth (YYYY-MM-DD) *',
                prefixIcon: Icon(Icons.cake_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _emergencyPhoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Emergency Contact Mobile *',
                prefixIcon: Icon(Icons.phone_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 12),

            const Text('Operating City & Preferred Delivery Zone *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _selectedCity,
              isExpanded: true,
              decoration: const InputDecoration(prefixIcon: Icon(Icons.location_on_outlined, size: 20)),
              items: _cities.map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 13)))).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedCity = val);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleStep() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('STEP 2: VEHICLE SELECTION & REGISTRATION', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textSecondary)),
            const SizedBox(height: 14),

            const Text('Select Your Delivery Vehicle Type *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: ['Bike', 'EV Scooter', 'Bicycle'].map((type) {
                final isSel = _vehicleType == type;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Center(child: Text(type, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isSel ? Colors.white : AppColors.textPrimary))),
                      selected: isSel,
                      selectedColor: AppColors.primary,
                      onSelected: (sel) {
                        if (sel) setState(() => _vehicleType = type);
                      },
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _vehicleNumberController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Vehicle Registration Number (RC) *',
                hintText: 'e.g. KA-05-EJ-1234',
                prefixIcon: Icon(Icons.confirmation_number_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _vehicleModelController,
              decoration: const InputDecoration(
                labelText: 'Vehicle Make & Model',
                hintText: 'e.g. Hero Splendor / Honda Activa',
                prefixIcon: Icon(Icons.two_wheeler_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 16),

            // RC Upload simulation
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  const Icon(Icons.file_present_rounded, color: AppColors.primary, size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Vehicle RC Document Scan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        Text(_rcUploaded ? 'rc_registration_scan.jpg (Uploaded)' : 'Upload Clear RC Photo', style: TextStyle(fontSize: 11, color: _rcUploaded ? AppColors.vegGreen : AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() => _rcUploaded = true);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ RC Document uploaded to Firebase Storage.')));
                    },
                    child: const Text('UPLOAD', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.primary)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLicenseStep() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('STEP 3: DRIVING LICENSE & GOVERNMENT ID', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textSecondary)),
            const SizedBox(height: 14),

            TextField(
              controller: _licenseNumberController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Driving License Number *',
                hintText: 'e.g. KA0520180012345',
                prefixIcon: Icon(Icons.badge_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _aadhaarNumberController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '12-Digit Aadhaar Card Number *',
                hintText: '1234 5678 9012',
                prefixIcon: Icon(Icons.fingerprint_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _panNumberController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'PAN Card Number',
                hintText: 'ABCDE1234F',
                prefixIcon: Icon(Icons.credit_card_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 16),

            // Driving License Document upload simulation
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified_user, color: AppColors.vegGreen, size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Driving License Photo (Front & Back)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        Text(_dlUploaded ? 'driving_license_valid.jpg (Uploaded)' : 'Upload DL Scan', style: TextStyle(fontSize: 11, color: _dlUploaded ? AppColors.vegGreen : AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() => _dlUploaded = true);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Driving License uploaded to Firebase Storage.')));
                    },
                    child: const Text('UPLOAD', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.primary)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBankStep() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('STEP 4: BANK ACCOUNT & PAYOUT DETAILS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            const Text('Daily & weekly earnings will be deposited directly to this verified bank account.', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            const SizedBox(height: 14),

            TextField(
              controller: _accountHolderController,
              decoration: const InputDecoration(
                labelText: 'Account Holder Full Name *',
                prefixIcon: Icon(Icons.person_pin_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _bankNameController,
              decoration: const InputDecoration(
                labelText: 'Bank Name *',
                hintText: 'e.g. HDFC Bank, SBI, ICICI Bank',
                prefixIcon: Icon(Icons.account_balance_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _bankAccountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Bank Account Number *',
                prefixIcon: Icon(Icons.credit_card_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _bankIfscController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Bank IFSC Code *',
                hintText: 'e.g. HDFC0001234',
                prefixIcon: Icon(Icons.password_outlined, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('STEP 5: REVIEW KYC SUMMARY', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textSecondary)),
                const Divider(height: 20),
                _buildSummaryRow('Rider Name:', _nameController.text.trim()),
                _buildSummaryRow('Mobile:', widget.user.phone),
                _buildSummaryRow('Delivery City:', _selectedCity),
                _buildSummaryRow('Vehicle:', '$_vehicleType (${_vehicleNumberController.text.trim()})'),
                _buildSummaryRow('Driving License:', _licenseNumberController.text.trim()),
                _buildSummaryRow('Aadhaar Number:', _aadhaarNumberController.text.trim()),
                _buildSummaryRow('Bank & IFSC:', '${_bankNameController.text.trim()} • ${_bankIfscController.text.trim()}'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        Card(
          color: AppColors.primaryLight.withOpacity(0.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Checkbox(
                  value: _agreedToTerms,
                  activeColor: AppColors.primary,
                  onChanged: (val) => setState(() => _agreedToTerms = val ?? false),
                ),
                const Expanded(
                  child: Text(
                    'I hereby confirm all provided information and documents are authentic and agree to the PriBite Delivery Partner Code of Conduct and Safety Guidelines.',
                    style: TextStyle(fontSize: 11, color: AppColors.textPrimary, height: 1.3),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
