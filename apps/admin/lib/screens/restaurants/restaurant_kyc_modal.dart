import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';

class AdminRestaurantModel {
  final String id;
  final String ownerId;
  final String ownerName;
  final String ownerPhone;
  final String ownerEmail;
  final String name;
  final String description;
  final List<String> cuisines;
  final double lat;
  final double lng;
  final String address;
  final String city;
  final String status; // 'pending', 'approved', 'suspended'
  final String openingTime;
  final String closingTime;
  final int averagePrepMinutes;
  final String fssaiLicense;
  final String gstinNumber;
  final String bankAccountNumber;
  final String bankIfsc;
  final double commissionRate; // e.g. 15.0
  final double rating;
  final int totalReviews;
  final int totalOrders;
  final int lifetimeGmvMinor;
  final String? rejectionReason;

  const AdminRestaurantModel({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.ownerPhone,
    required this.ownerEmail,
    required this.name,
    required this.description,
    required this.cuisines,
    required this.lat,
    required this.lng,
    required this.address,
    this.city = 'Bengaluru',
    this.status = 'approved',
    this.openingTime = '11:00 AM',
    this.closingTime = '11:00 PM',
    this.averagePrepMinutes = 20,
    required this.fssaiLicense,
    this.gstinNumber = '29ABCDE1234F1Z5',
    this.bankAccountNumber = '98765432101234',
    this.bankIfsc = 'HDFC0001234',
    this.commissionRate = 15.0,
    this.rating = 4.6,
    this.totalReviews = 340,
    this.totalOrders = 820,
    this.lifetimeGmvMinor = 48500000, // ₹4,85,000.00
    this.rejectionReason,
  });
}

class RestaurantKycModal extends StatefulWidget {
  final AdminRestaurantModel restaurant;
  final Function(AdminRestaurantModel approved) onApprove;
  final Function(AdminRestaurantModel rejected) onReject;

  const RestaurantKycModal({
    super.key,
    required this.restaurant,
    required this.onApprove,
    required this.onReject,
  });

  static void show(
    BuildContext context, {
    required AdminRestaurantModel restaurant,
    required Function(AdminRestaurantModel approved) onApprove,
    required Function(AdminRestaurantModel rejected) onReject,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => RestaurantKycModal(
        restaurant: restaurant,
        onApprove: onApprove,
        onReject: onReject,
      ),
    );
  }

  @override
  State<RestaurantKycModal> createState() => _RestaurantKycModalState();
}

class _RestaurantKycModalState extends State<RestaurantKycModal> {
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
        title: const Text('Reject Restaurant Application', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Specify the reason for rejecting the onboarding request. The partner will be notified to correct and resubmit documents.',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _rejectReasonCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'e.g. Expired FSSAI certificate, Missing bank cancelled cheque...',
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
                  : 'Document verification failed. Please upload valid FSSAI & Bank details.';
              Navigator.pop(ctx);
              Navigator.pop(context);
              widget.onReject(AdminRestaurantModel(
                id: widget.restaurant.id,
                ownerId: widget.restaurant.ownerId,
                ownerName: widget.restaurant.ownerName,
                ownerPhone: widget.restaurant.ownerPhone,
                ownerEmail: widget.restaurant.ownerEmail,
                name: widget.restaurant.name,
                description: widget.restaurant.description,
                cuisines: widget.restaurant.cuisines,
                lat: widget.restaurant.lat,
                lng: widget.restaurant.lng,
                address: widget.restaurant.address,
                city: widget.restaurant.city,
                status: 'suspended',
                openingTime: widget.restaurant.openingTime,
                closingTime: widget.restaurant.closingTime,
                averagePrepMinutes: widget.restaurant.averagePrepMinutes,
                fssaiLicense: widget.restaurant.fssaiLicense,
                gstinNumber: widget.restaurant.gstinNumber,
                bankAccountNumber: widget.restaurant.bankAccountNumber,
                bankIfsc: widget.restaurant.bankIfsc,
                commissionRate: widget.restaurant.commissionRate,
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
    final r = widget.restaurant;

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
                      child: const Icon(Icons.verified_user, color: AppColors.primary, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('${r.cuisines.join(", ")} • ${r.city}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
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
                  // Merchant Contact Card
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade200)),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('OWNER & CONTACT PROFILE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.textSecondary)),
                          const SizedBox(height: 8),
                          _buildFieldRow(Icons.person, 'Owner Name', r.ownerName),
                          _buildFieldRow(Icons.phone, 'Phone Number', r.ownerPhone),
                          _buildFieldRow(Icons.email, 'Email Address', r.ownerEmail),
                          _buildFieldRow(Icons.location_on, 'Outlet Address', r.address),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Legal Documents Audit
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade200)),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('LEGAL & COMPLIANCE VERIFICATION', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.textSecondary)),
                          const SizedBox(height: 10),
                          _buildDocumentItem('FSSAI Food Safety License', r.fssaiLicense, '14-Digit Government Food License (Active & Verified)', Icons.restaurant, AppColors.vegGreen),
                          const Divider(height: 16),
                          _buildDocumentItem('GSTIN Tax Registration', r.gstinNumber, 'State GST Identification Certificate', Icons.receipt_long, AppColors.primary),
                          const Divider(height: 16),
                          _buildDocumentItem('Settlement Bank Account', '${r.bankAccountNumber} (IFSC: ${r.bankIfsc})', 'Verified for Automated Weekly Payouts', Icons.account_balance, Colors.blue.shade700),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Operating Timings & Hygiene
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade200)),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('OPERATIONAL READINESS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.textSecondary)),
                          const SizedBox(height: 8),
                          _buildFieldRow(Icons.access_time, 'Daily Operating Hours', '${r.openingTime} - ${r.closingTime}'),
                          _buildFieldRow(Icons.timer, 'Average Kitchen Prep Time', '${r.averagePrepMinutes} Minutes'),
                          _buildFieldRow(Icons.clean_hands, 'Hygiene & Cleanliness Audit', 'Rating: 4.8 / 5.0 (Passed Inspection)'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Bottom Approval Bar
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
                    label: const Text('APPROVE & ONBOARD PARTNER ➔', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.vegGreen,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      widget.onApprove(AdminRestaurantModel(
                        id: r.id,
                        ownerId: r.ownerId,
                        ownerName: r.ownerName,
                        ownerPhone: r.ownerPhone,
                        ownerEmail: r.ownerEmail,
                        name: r.name,
                        description: r.description,
                        cuisines: r.cuisines,
                        lat: r.lat,
                        lng: r.lng,
                        address: r.address,
                        city: r.city,
                        status: 'approved',
                        openingTime: r.openingTime,
                        closingTime: r.closingTime,
                        averagePrepMinutes: r.averagePrepMinutes,
                        fssaiLicense: r.fssaiLicense,
                        gstinNumber: r.gstinNumber,
                        bankAccountNumber: r.bankAccountNumber,
                        bankIfsc: r.bankIfsc,
                        commissionRate: r.commissionRate,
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
