import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';

class AdminRiderModel {
  final String uid;
  final String name;
  final String phone;
  final String email;
  final String vehicleType; // 'EV Scooter', 'Motorcycle', 'Bicycle'
  final String vehicleNumber;
  final String licenseNumber;
  final String nationalIdNumber; // Aadhaar / PAN
  final String bankAccountNumber;
  final String bankIfsc;
  final String status; // 'pendingKyc', 'active', 'suspended'
  final bool isOnline;
  final bool isBusy;
  final double currentLat;
  final double currentLng;
  final String lastHeartbeat;
  final int batteryPercent;
  final double rating;
  final int totalDeliveries;
  final int totalEarningsMinor;
  final int codCollectedMinor;
  final double acceptanceRate;
  final double completionRate;
  final double cancellationRate;
  final String? rejectionReason;

  const AdminRiderModel({
    required this.uid,
    required this.name,
    required this.phone,
    this.email = 'rider@pribite.com',
    required this.vehicleType,
    required this.vehicleNumber,
    required this.licenseNumber,
    this.nationalIdNumber = 'XXXX-XXXX-9812',
    this.bankAccountNumber = '98765432109988',
    this.bankIfsc = 'HDFC0001234',
    this.status = 'active',
    this.isOnline = true,
    this.isBusy = false,
    this.currentLat = 12.9716,
    this.currentLng = 77.5946,
    this.lastHeartbeat = '12s ago',
    this.batteryPercent = 84,
    this.rating = 4.9,
    this.totalDeliveries = 412,
    this.totalEarningsMinor = 2845000, // ₹28,450.00
    this.codCollectedMinor = 124000, // ₹1,240.00
    this.acceptanceRate = 96.4,
    this.completionRate = 99.1,
    this.cancellationRate = 0.9,
    this.rejectionReason,
  });
}

class RiderKycModal extends StatefulWidget {
  final AdminRiderModel rider;
  final Function(AdminRiderModel approved) onApprove;
  final Function(AdminRiderModel rejected) onReject;

  const RiderKycModal({
    super.key,
    required this.rider,
    required this.onApprove,
    required this.onReject,
  });

  static void show(
    BuildContext context, {
    required AdminRiderModel rider,
    required Function(AdminRiderModel approved) onApprove,
    required Function(AdminRiderModel rejected) onReject,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => RiderKycModal(
        rider: rider,
        onApprove: onApprove,
        onReject: onReject,
      ),
    );
  }

  @override
  State<RiderKycModal> createState() => _RiderKycModalState();
}

class _RiderKycModalState extends State<RiderKycModal> {
  final _rejectReasonCtrl = TextEditingController();

  @override
  void dispose() {
    _rejectReasonCtrl.dispose();
    super.dispose();
  }

  void _handleRejectDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject Rider KYC Application', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Specify why the onboarding application is rejected. The rider will be notified to re-upload documents.',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _rejectReasonCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'e.g. Blurred Driving License photo, Expired vehicle insurance...',
                hintStyle: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.nonVegRed),
            onPressed: () {
              final reason = _rejectReasonCtrl.text.trim().isNotEmpty
                  ? _rejectReasonCtrl.text.trim()
                  : 'Document verification failed. Please upload a clear photo of your Driving License & Vehicle RC.';
              Navigator.pop(ctx);
              Navigator.pop(context);
              widget.onReject(AdminRiderModel(
                uid: widget.rider.uid,
                name: widget.rider.name,
                phone: widget.rider.phone,
                email: widget.rider.email,
                vehicleType: widget.rider.vehicleType,
                vehicleNumber: widget.rider.vehicleNumber,
                licenseNumber: widget.rider.licenseNumber,
                nationalIdNumber: widget.rider.nationalIdNumber,
                bankAccountNumber: widget.rider.bankAccountNumber,
                bankIfsc: widget.rider.bankIfsc,
                status: 'suspended',
                isOnline: false,
                isBusy: false,
                rejectionReason: reason,
              ));
            },
            child: const Text('CONFIRM REJECTION', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.rider;

    return Material(
      color: Colors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.88,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.two_wheeler, color: AppColors.primary, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('${r.phone} • ${r.vehicleType}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ],
                ),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const Divider(height: 20),

            // Scrollable KYC Document Review
            Expanded(
              child: ListView(
                children: [
                  // Personal Profile & Contact
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade200)),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('PERSONAL & CONTACT PROFILE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.textSecondary)),
                          const SizedBox(height: 8),
                          _buildFieldRow(Icons.person, 'Full Legal Name', r.name),
                          _buildFieldRow(Icons.phone, 'Phone Number', r.phone),
                          _buildFieldRow(Icons.email, 'Email Address', r.email),
                          _buildFieldRow(Icons.badge, 'National ID / Aadhaar', r.nationalIdNumber),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Vehicle & License Verification
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade200)),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('VEHICLE & DRIVING CREDENTIALS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.textSecondary)),
                          const SizedBox(height: 10),
                          _buildDocumentItem('Driving License (DL)', r.licenseNumber, '16-Digit Commercial 2-Wheeler License (Valid till 2032)', Icons.credit_card, AppColors.vegGreen),
                          const Divider(height: 16),
                          _buildDocumentItem('Vehicle Registration (RC)', '${r.vehicleNumber} (${r.vehicleType})', 'State Transport Department Verified', Icons.electric_scooter, AppColors.primary),
                          const Divider(height: 16),
                          _buildDocumentItem('Direct Payout Bank Account', '${r.bankAccountNumber} (IFSC: ${r.bankIfsc})', 'Verified for Automated Weekly Trip Deposits', Icons.account_balance, Colors.blue.shade700),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Safety & Training Clearance
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade200)),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('SAFETY & ONBOARDING TRAINING', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.textSecondary)),
                          const SizedBox(height: 8),
                          _buildFieldRow(Icons.sports_motorsports, 'Safety Gear & Helmet Verification', 'Verified Photo with ISI Helmet'),
                          _buildFieldRow(Icons.school, 'Partner Onboarding Module', '100% Completed (Passed Food Handling & COD Policy)'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Bottom Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.cancel, color: AppColors.nonVegRed, size: 18),
                    label: const Text('REJECT APPLICATION', style: TextStyle(color: AppColors.nonVegRed, fontWeight: FontWeight.bold, fontSize: 12)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: AppColors.nonVegRed),
                    ),
                    onPressed: _handleRejectDialog,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.check_circle, color: Colors.white, size: 18),
                    label: const Text('APPROVE & ACTIVATE FLEET ➔', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.vegGreen,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      widget.onApprove(AdminRiderModel(
                        uid: r.uid,
                        name: r.name,
                        phone: r.phone,
                        email: r.email,
                        vehicleType: r.vehicleType,
                        vehicleNumber: r.vehicleNumber,
                        licenseNumber: r.licenseNumber,
                        nationalIdNumber: r.nationalIdNumber,
                        bankAccountNumber: r.bankAccountNumber,
                        bankIfsc: r.bankIfsc,
                        status: 'active',
                        isOnline: true,
                        isBusy: false,
                        currentLat: r.currentLat,
                        currentLng: r.currentLng,
                        lastHeartbeat: 'Just now',
                        batteryPercent: r.batteryPercent,
                        rating: r.rating,
                        totalDeliveries: r.totalDeliveries,
                        totalEarningsMinor: r.totalEarningsMinor,
                        codCollectedMinor: r.codCollectedMinor,
                        acceptanceRate: r.acceptanceRate,
                        completionRate: r.completionRate,
                        cancellationRate: r.cancellationRate,
                      ));
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 11, color: AppColors.textPrimary), overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }

  Widget _buildDocumentItem(String title, String docNumber, String subtitle, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              Text('Doc No: $docNumber', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
              Text(subtitle, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(color: AppColors.vegGreen.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
          child: const Text('VERIFIED', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.vegGreen)),
        ),
      ],
    );
  }
}
