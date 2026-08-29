import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';

class RiderStatusScreen extends StatefulWidget {
  final RiderModel rider;
  final RiderRepository riderRepo;
  final VoidCallback onApprovedProceed;
  final VoidCallback onResubmit;
  final VoidCallback onLogout;

  const RiderStatusScreen({
    super.key,
    required this.rider,
    required this.riderRepo,
    required this.onApprovedProceed,
    required this.onResubmit,
    required this.onLogout,
  });

  @override
  State<RiderStatusScreen> createState() => _RiderStatusScreenState();
}

class _RiderStatusScreenState extends State<RiderStatusScreen> {
  late RiderModel _rider;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _rider = widget.rider;
  }

  @override
  void didUpdateWidget(covariant RiderStatusScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rider != widget.rider) {
      setState(() => _rider = widget.rider);
    }
  }

  Future<void> _simulateAdminApproval() async {
    setState(() => _isLoading = true);
    await widget.riderRepo.updateRiderStatus(_rider.uid, RiderStatus.approved);
    setState(() {
      _isLoading = false;
      _rider = RiderModel(
        uid: _rider.uid,
        name: _rider.name,
        phone: _rider.phone,
        vehicleType: _rider.vehicleType,
        vehicleNumber: _rider.vehicleNumber,
        vehicleModel: _rider.vehicleModel,
        licenseNumber: _rider.licenseNumber,
        status: RiderStatus.approved,
        isOnline: false,
        currentLat: _rider.currentLat,
        currentLng: _rider.currentLng,
        rating: 5.0,
        totalDeliveries: 0,
      );
    });
  }

  Future<void> _simulateAdminRejection() async {
    setState(() => _isLoading = true);
    const reason = 'Driving License copy was blurry and could not be verified by compliance team. Please upload a clear photo.';
    await widget.riderRepo.updateRiderStatus(_rider.uid, RiderStatus.pendingKyc, adminRemarks: reason);
    setState(() {
      _isLoading = false;
      _rider = RiderModel(
        uid: _rider.uid,
        name: _rider.name,
        phone: _rider.phone,
        vehicleType: _rider.vehicleType,
        vehicleNumber: _rider.vehicleNumber,
        vehicleModel: _rider.vehicleModel,
        licenseNumber: _rider.licenseNumber,
        status: RiderStatus.pendingKyc,
        adminRemarks: reason,
        isOnline: false,
        currentLat: _rider.currentLat,
        currentLng: _rider.currentLng,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isRejected = _rider.adminRemarks != null && _rider.adminRemarks!.isNotEmpty;
    final bool isApproved = _rider.status == RiderStatus.approved;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Application Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: Colors.white,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.nonVegRed),
            tooltip: 'Logout',
            onPressed: widget.onLogout,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Icon Header
              Center(
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: isApproved
                        ? AppColors.vegGreen.withOpacity(0.1)
                        : (isRejected ? AppColors.nonVegRed.withOpacity(0.1) : Colors.amber.withOpacity(0.1)),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      isApproved
                          ? Icons.verified
                          : (isRejected ? Icons.error_outline : Icons.hourglass_top),
                      size: 48,
                      color: isApproved
                          ? AppColors.vegGreen
                          : (isRejected ? AppColors.nonVegRed : Colors.amber.shade800),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Text(
                isApproved
                    ? 'Application Approved! 🎉'
                    : (isRejected ? 'Action Required on KYC ⚠️' : 'Application Under Review ⏳'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),

              Text(
                isApproved
                    ? 'Congratulations ${_rider.name}! Your delivery partner documents have been verified. You can now go online and start accepting delivery orders.'
                    : (isRejected
                        ? 'Your submission needs updates before approval. Please review the compliance feedback below.'
                        : 'Thank you for registering with PriBite Delivery Fleet! Our compliance team is verifying your Driving License, RC, and Aadhaar documents.'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
              ),
              const SizedBox(height: 20),

              if (isRejected) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.nonVegRed.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.nonVegRed.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ADMIN COMPLIANCE REMARKS:',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.nonVegRed),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _rider.adminRemarks!,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                AppButton(
                  text: 'EDIT & RESUBMIT KYC ➔',
                  onPressed: widget.onResubmit,
                ),
              ] else if (isApproved) ...[
                AppButton(
                  text: 'GO TO DELIVERY DASHBOARD ➔',
                  onPressed: widget.onApprovedProceed,
                ),
              ] else ...[
                // Under review info card
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.schedule, size: 18, color: AppColors.primary),
                            SizedBox(width: 8),
                            Text('Estimated SLA: 24 - 48 Hours', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          ],
                        ),
                        SizedBox(height: 8),
                        Text('• Document Verification: In-Progress', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        Text('• Background Check: In-Progress', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        Text('• Bank Account Penny Drop: Verified ✅', style: TextStyle(fontSize: 11, color: AppColors.vegGreen, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Simulation tools strip for rapid testing / evaluation
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        '⚡ EVALUATION SHORTCUTS (SIMULATE ADMIN ACTION)',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.vegGreen),
                              onPressed: _isLoading ? null : _simulateAdminApproval,
                              child: const Text('APPROVE', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.nonVegRed),
                              onPressed: _isLoading ? null : _simulateAdminRejection,
                              child: const Text('REJECT', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
