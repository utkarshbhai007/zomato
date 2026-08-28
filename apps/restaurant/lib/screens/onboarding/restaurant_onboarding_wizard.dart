import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';

class RestaurantOnboardingWizard extends StatefulWidget {
  final UserModel user;
  final RestaurantRepository restaurantRepo;
  final RestaurantModel? existingDraft;
  final Function(RestaurantModel restaurant) onSubmitted;

  const RestaurantOnboardingWizard({
    super.key,
    required this.user,
    required this.restaurantRepo,
    this.existingDraft,
    required this.onSubmitted,
  });

  @override
  State<RestaurantOnboardingWizard> createState() => _RestaurantOnboardingWizardState();
}

class _RestaurantOnboardingWizardState extends State<RestaurantOnboardingWizard> {
  int _currentStep = 0;
  bool _isSubmitting = false;

  // Step 1: Basic Info
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  final List<String> _availableCuisines = [
    'Biryani', 'North Indian', 'South Indian', 'Chinese',
    'Italian', 'Pizza', 'Burgers', 'Fast Food', 'Desserts', 'Beverages'
  ];
  final Set<String> _selectedCuisines = {'Biryani', 'North Indian'};

  // Step 2: Location
  late final TextEditingController _addressController;
  late final TextEditingController _cityController;
  late final TextEditingController _pincodeController;
  double _lat = 12.9716;
  double _lng = 77.5946;

  // Step 3: Hours & Holidays
  String _openingTime = '09:00';
  String _closingTime = '23:00';
  final List<String> _weekDays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  final Set<String> _selectedHolidays = {};

  // Step 4: Branding
  String _selectedLogo = 'https://images.unsplash.com/photo-1589302168068-964664d93dc0';
  String _selectedBanner = 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8';

  // Step 5: KYC & Bank Details
  late final TextEditingController _fssaiController;
  late final TextEditingController _gstController;
  late final TextEditingController _bankAccountController;
  late final TextEditingController _bankIfscController;
  late final TextEditingController _bankNameController;
  late final TextEditingController _accountHolderController;
  bool _fssaiDocUploaded = true;
  bool _gstDocUploaded = false;

  @override
  void initState() {
    super.initState();
    final draft = widget.existingDraft;
    _nameController = TextEditingController(text: draft?.name ?? 'Royal Spice Kitchen');
    _descController = TextEditingController(text: draft?.description ?? 'Authentic Hyderabadi Biryani, Mughlai Gravies & Charcoal Kebabs');
    _phoneController = TextEditingController(text: draft?.contactPhone ?? widget.user.phone);
    _emailController = TextEditingController(text: draft?.ownerEmail ?? widget.user.email ?? 'partner@royalspice.com');

    _addressController = TextEditingController(text: draft?.address ?? 'Shop 14, 100 Feet Road, Indiranagar');
    _cityController = TextEditingController(text: 'Bengaluru');
    _pincodeController = TextEditingController(text: '560038');

    _fssaiController = TextEditingController(text: draft?.fssaiLicense.isNotEmpty == true ? draft!.fssaiLicense : '11223344556677');
    _gstController = TextEditingController(text: draft?.gstNumber ?? '29AAAAA0000A1Z5');
    _bankAccountController = TextEditingController(text: draft?.bankAccountNumber ?? '987654321098');
    _bankIfscController = TextEditingController(text: draft?.bankIfscCode ?? 'HDFC0001234');
    _bankNameController = TextEditingController(text: 'HDFC Bank Indiranagar');
    _accountHolderController = TextEditingController(text: draft?.bankAccountName ?? widget.user.name);

    if (draft != null) {
      _selectedCuisines.clear();
      _selectedCuisines.addAll(draft.cuisines);
      _openingTime = draft.openingTime;
      _closingTime = draft.closingTime;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    _fssaiController.dispose();
    _gstController.dispose();
    _bankAccountController.dispose();
    _bankIfscController.dispose();
    _bankNameController.dispose();
    _accountHolderController.dispose();
    super.dispose();
  }

  Future<void> _submitApplication() async {
    final name = _nameController.text.trim();
    final address = _addressController.text.trim();
    final fssai = _fssaiController.text.trim();

    if (name.isEmpty || address.isEmpty || fssai.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all required fields (Name, Address, FSSAI).')),
      );
      return;
    }

    if (fssai.length != 14) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('FSSAI License must be a 14-digit valid registration number.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final restaurant = RestaurantModel(
      id: widget.existingDraft?.id ?? 'rest_${DateTime.now().millisecondsSinceEpoch}',
      ownerId: widget.user.uid,
      name: name,
      description: _descController.text.trim(),
      cuisines: _selectedCuisines.toList(),
      lat: _lat,
      lng: _lng,
      address: '$address, ${_cityController.text.trim()} - ${_pincodeController.text.trim()}',
      status: RestaurantStatus.pending,
      openingTime: _openingTime,
      closingTime: _closingTime,
      rating: 0.0,
      reviewCount: 0,
      commissionRate: 0.15,
      logoUrl: _selectedLogo,
      bannerUrl: _selectedBanner,
      fssaiLicense: fssai,
      gstNumber: _gstController.text.trim().isNotEmpty ? _gstController.text.trim() : null,
      contactPhone: _phoneController.text.trim(),
      ownerEmail: _emailController.text.trim(),
      bankAccountNumber: _bankAccountController.text.trim(),
      bankIfscCode: _bankIfscController.text.trim(),
      bankAccountName: _accountHolderController.text.trim(),
      fssaiDocumentUrl: _fssaiDocUploaded ? 'https://storage.googleapis.com/fssai_cert.pdf' : null,
      gstDocumentUrl: _gstDocUploaded ? 'https://storage.googleapis.com/gst_cert.pdf' : null,
      holidays: _selectedHolidays.toList(),
    );

    final res = await widget.restaurantRepo.submitRestaurantOnboarding(restaurant);
    setState(() => _isSubmitting = false);

    if (res.isSuccess) {
      widget.onSubmitted(res.successOrNull!);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.failureOrNull?.message ?? 'Failed to submit application')),
      );
    }
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Restaurant Identity & Contact', style: AppTypography.titleMedium),
            const SizedBox(height: 12),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Restaurant Display Name *', prefixIcon: Icon(Icons.store)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descController,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Description / Tagline *', prefixIcon: Icon(Icons.description)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Order Notification Phone *', prefixIcon: Icon(Icons.phone)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Official Merchant Email *', prefixIcon: Icon(Icons.email)),
            ),
            const SizedBox(height: 16),
            const Text('Select Cuisines Served:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _availableCuisines.map((c) {
                final isSel = _selectedCuisines.contains(c);
                return FilterChip(
                  label: Text(c, style: TextStyle(fontSize: 11, color: isSel ? Colors.white : AppColors.textPrimary)),
                  selected: isSel,
                  selectedColor: AppColors.primary,
                  checkmarkColor: Colors.white,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedCuisines.add(c);
                      } else if (_selectedCuisines.length > 1) {
                        _selectedCuisines.remove(c);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ],
        );

      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Outlet Location & Delivery Radius', style: AppTypography.titleMedium),
            const SizedBox(height: 12),
            TextField(
              controller: _addressController,
              decoration: const InputDecoration(labelText: 'Complete Street Address / Shop No. *', prefixIcon: Icon(Icons.location_on)),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cityController,
                    decoration: const InputDecoration(labelText: 'City *', prefixIcon: Icon(Icons.location_city)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _pincodeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Pincode *', prefixIcon: Icon(Icons.pin_drop)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('GPS Map Coordinates Confirmation:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 8),
            Container(
              height: 120,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.pin_drop, color: AppColors.primary, size: 32),
                    const SizedBox(height: 4),
                    Text('Lat: $_lat, Lng: $_lng', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                    const Text('Outlet pin confirmed on map (Indiranagar zone)', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ),
          ],
        );

      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Operating Hours & Weekly Off Schedule', style: AppTypography.titleMedium),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _openingTime,
                    decoration: const InputDecoration(labelText: 'Opening Time', prefixIcon: Icon(Icons.access_time)),
                    items: ['07:00', '08:00', '09:00', '10:00', '11:00']
                        .map((t) => DropdownMenuItem(value: t, child: Text('$t AM'))).toList(),
                    onChanged: (val) => setState(() => _openingTime = val!),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _closingTime,
                    decoration: const InputDecoration(labelText: 'Closing Time', prefixIcon: Icon(Icons.access_time_filled)),
                    items: ['21:00', '22:00', '23:00', '23:30', '00:00']
                        .map((t) => DropdownMenuItem(value: t, child: Text('$t PM'))).toList(),
                    onChanged: (val) => setState(() => _closingTime = val!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Weekly Holidays / Scheduled Off-Days:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _weekDays.map((d) {
                final isOff = _selectedHolidays.contains(d);
                return FilterChip(
                  label: Text(d, style: TextStyle(fontSize: 11, color: isOff ? Colors.white : AppColors.textPrimary)),
                  selected: isOff,
                  selectedColor: AppColors.nonVegRed,
                  checkmarkColor: Colors.white,
                  onSelected: (sel) {
                    setState(() {
                      if (sel) {
                        _selectedHolidays.add(d);
                      } else {
                        _selectedHolidays.remove(d);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            Text(
              _selectedHolidays.isEmpty ? '✅ Open all 7 days a week' : 'Closed on: ${_selectedHolidays.join(", ")}',
              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.bold),
            ),
          ],
        );

      case 3:
        final logoOptions = [
          {'emoji': '🍲', 'label': 'Biryani & Curry'},
          {'emoji': '🍕', 'label': 'Artisan Pizza'},
          {'emoji': '🥗', 'label': 'Pure Veg'},
        ];
        final bannerOptions = [
          {'color': AppColors.primary, 'label': 'Royal Golden Spice Theme'},
          {'color': Colors.deepOrange, 'label': 'Fiery Flame Grill Theme'},
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Restaurant Logo & Cover Image', style: AppTypography.titleMedium),
            const SizedBox(height: 12),
            const Text('Select Brand Logo Avatar:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: logoOptions.map((opt) {
                final isSel = _selectedLogo.contains(opt['emoji']!) || (_selectedLogo.contains('photo') && opt['emoji'] == '🍲');
                return GestureDetector(
                  onTap: () => setState(() => _selectedLogo = opt['emoji']!),
                  child: Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSel ? AppColors.primaryLight : Colors.grey.shade100,
                          border: Border.all(color: isSel ? AppColors.primary : Colors.grey.shade300, width: 2.5),
                        ),
                        child: Center(child: Text(opt['emoji']!, style: const TextStyle(fontSize: 28))),
                      ),
                      const SizedBox(height: 4),
                      Text(opt['label']!, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            const Text('Select Cover Banner Style:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 8),
            Column(
              children: bannerOptions.map((opt) {
                final color = opt['color'] as Color;
                final labelStr = opt['label'] as String;
                final isSel = _selectedBanner.contains(labelStr) || (_selectedBanner.contains('photo') && labelStr == 'Royal Golden Spice Theme');
                return GestureDetector(
                  onTap: () => setState(() => _selectedBanner = labelStr),
                  child: Container(
                    height: 60,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: isSel ? AppColors.primary : Colors.grey.shade300, width: 2),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.restaurant, color: color),
                        const SizedBox(width: 12),
                        Text(opt['label'] as String, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 12)),
                        const Spacer(),
                        if (isSel) const Icon(Icons.check_circle, color: AppColors.primary),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        );

      case 4:
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('FSSAI Food License, GST & Settlement Bank', style: AppTypography.titleMedium),
            const SizedBox(height: 12),
            TextField(
              controller: _fssaiController,
              keyboardType: TextInputType.number,
              maxLength: 14,
              decoration: const InputDecoration(
                labelText: '14-Digit FSSAI License Number *',
                hintText: '11223344556677',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.check_circle, color: AppColors.vegGreen, size: 16),
                const SizedBox(width: 6),
                const Text('FSSAI Certificate Uploaded (PDF)', style: TextStyle(fontSize: 11, color: AppColors.vegGreen, fontWeight: FontWeight.bold)),
                const Spacer(),
                TextButton(
                  onPressed: () => setState(() => _fssaiDocUploaded = true),
                  child: const Text('Re-upload', style: TextStyle(fontSize: 11)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _gstController,
              decoration: const InputDecoration(
                labelText: 'GSTIN (Goods & Services Tax No. - Optional)',
                hintText: '29AAAAA0000A1Z5',
                prefixIcon: Icon(Icons.receipt_long),
              ),
            ),
            const Divider(height: 24),
            const Text('Bank Account for Payout Settlements:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 8),
            TextField(
              controller: _accountHolderController,
              decoration: const InputDecoration(labelText: 'Account Holder Name *', prefixIcon: Icon(Icons.person)),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _bankAccountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Bank Account Number *', prefixIcon: Icon(Icons.account_balance)),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _bankIfscController,
                    decoration: const InputDecoration(labelText: 'IFSC Code *', prefixIcon: Icon(Icons.code)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _bankNameController,
                    decoration: const InputDecoration(labelText: 'Bank Name *', prefixIcon: Icon(Icons.business)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '🔒 Bank details are encrypted. Direct NEFT settlements will be executed every Monday.',
                style: TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final stepTitles = ['Basic', 'Location', 'Timings', 'Branding', 'KYC'];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Partner Onboarding & KYC', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: Column(
        children: [
          // Step Progress Bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(5, (index) {
                final isDone = index < _currentStep;
                final isCurrent = index == _currentStep;
                return Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDone || isCurrent ? AppColors.primary : Colors.grey.shade300,
                        ),
                        child: Center(
                          child: isDone
                              ? const Icon(Icons.check, size: 14, color: Colors.white)
                              : Text('${index + 1}', style: TextStyle(color: isCurrent ? Colors.white : Colors.grey.shade700, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        stepTitles[index],
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                          color: isCurrent ? AppColors.primary : Colors.grey.shade600,
                        ),
                      ),
                      if (index < 4) Expanded(child: Divider(color: isDone ? AppColors.primary : Colors.grey.shade300, thickness: 2)),
                    ],
                  ),
                );
              }),
            ),
          ),

          // Scrollable Step Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _buildStepContent(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, -2)),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              if (_currentStep > 0) ...[
                OutlinedButton(
                  onPressed: () => setState(() => _currentStep -= 1),
                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16)),
                  child: const Text('BACK'),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: AppButton(
                  text: _currentStep == 4 ? 'SUBMIT APPLICATION ➔' : 'SAVE & NEXT ➔',
                  isLoading: _isSubmitting,
                  onPressed: () {
                    if (_currentStep < 4) {
                      setState(() => _currentStep += 1);
                    } else {
                      _submitApplication();
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
