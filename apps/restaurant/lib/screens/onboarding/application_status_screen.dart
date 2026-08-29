import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';

class ApplicationStatusScreen extends StatelessWidget {
  final RestaurantModel restaurant;
  final VoidCallback onProceedToDashboard;
  final VoidCallback onEditAndResubmit;
  final VoidCallback onLogout;

  const ApplicationStatusScreen({
    super.key,
    required this.restaurant,
    required this.onProceedToDashboard,
    required this.onEditAndResubmit,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final status = restaurant.status;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Merchant Application Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: Colors.white,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.nonVegRed),
            tooltip: 'Logout',
            onPressed: onLogout,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),

              // Status Icon
              Center(
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: _getStatusColor(status).withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getStatusIcon(status),
                    color: _getStatusColor(status),
                    size: 48,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Status Title
              Center(
                child: Text(
                  _getStatusTitle(status),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 8),

              // Status Description
              Center(
                child: Text(
                  _getStatusDescription(status),
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 24),

              // Application Summary Card
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(restaurant.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          StatusChip(
                            label: status.name.toUpperCase(),
                            backgroundColor: _getStatusColor(status).withOpacity(0.1),
                            textColor: _getStatusColor(status),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Application ID: #${restaurant.id}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      Text('FSSAI Lic: ${restaurant.fssaiLicense}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      Text('Outlet Address: ${restaurant.address}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      if (restaurant.contactPhone != null)
                        Text('Contact: ${restaurant.contactPhone}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Admin Remarks (if rejected or suspended)
              if (status == RestaurantStatus.rejected && restaurant.adminRemarks != null) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.nonVegRed.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.nonVegRed.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.info_outline, color: AppColors.nonVegRed, size: 18),
                          SizedBox(width: 8),
                          Text('Admin Feedback & Rejection Reason:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.nonVegRed)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        restaurant.adminRemarks!,
                        style: const TextStyle(fontSize: 11, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              const SizedBox(height: 24),

              // Action CTA
              if (status == RestaurantStatus.approved) ...[
                AppButton(
                  text: 'ENTER RESTAURANT DASHBOARD ➔',
                  onPressed: onProceedToDashboard,
                ),
              ] else if (status == RestaurantStatus.rejected || status == RestaurantStatus.draft) ...[
                AppButton(
                  text: 'EDIT & RESUBMIT APPLICATION ➔',
                  onPressed: onEditAndResubmit,
                ),
              ] else if (status == RestaurantStatus.pending) ...[
                OutlinedButton.icon(
                  icon: const Icon(Icons.refresh, color: AppColors.primary),
                  label: const Text('CHECK LATEST REVIEW STATUS', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Checking review status with PriBite Onboarding Desk...')),
                    );
                  },
                ),
              ],

              const SizedBox(height: 12),
              Center(
                child: TextButton(
                  onPressed: onLogout,
                  child: const Text('Sign in with another account', style: TextStyle(color: Colors.grey, fontSize: 11)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(RestaurantStatus status) {
    switch (status) {
      case RestaurantStatus.approved:
        return AppColors.vegGreen;
      case RestaurantStatus.rejected:
      case RestaurantStatus.suspended:
        return AppColors.nonVegRed;
      case RestaurantStatus.pending:
        return AppColors.ratingGold;
      case RestaurantStatus.draft:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(RestaurantStatus status) {
    switch (status) {
      case RestaurantStatus.approved:
        return Icons.check_circle_outline;
      case RestaurantStatus.rejected:
        return Icons.cancel_outlined;
      case RestaurantStatus.suspended:
        return Icons.block;
      case RestaurantStatus.pending:
        return Icons.hourglass_top_outlined;
      case RestaurantStatus.draft:
        return Icons.edit_note;
    }
  }

  String _getStatusTitle(RestaurantStatus status) {
    switch (status) {
      case RestaurantStatus.approved:
        return 'Application Approved! 🎉';
      case RestaurantStatus.rejected:
        return 'Application Action Required';
      case RestaurantStatus.suspended:
        return 'Account Suspended';
      case RestaurantStatus.pending:
        return 'Application Under Review ⏳';
      case RestaurantStatus.draft:
        return 'Draft Application';
    }
  }

  String _getStatusDescription(RestaurantStatus status) {
    switch (status) {
      case RestaurantStatus.approved:
        return 'Your restaurant is verified and live on PriBite platform. You can now accept incoming orders and manage your menu.';
      case RestaurantStatus.rejected:
        return 'Our compliance team reviewed your KYC documents. Please resolve the remarks below and resubmit.';
      case RestaurantStatus.suspended:
        return 'Your merchant account has been temporarily suspended. Please contact partner support for assistance.';
      case RestaurantStatus.pending:
        return 'Our onboarding compliance team is reviewing your FSSAI certificate and bank details. Estimated review turnaround is 24-48 hours.';
      case RestaurantStatus.draft:
        return 'Your application has not been submitted yet. Please complete all steps and submit.';
    }
  }
}
