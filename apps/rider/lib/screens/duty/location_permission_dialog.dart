import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:ui/ui.dart';

enum LocationPermissionType {
  foreground,
  background,
}

class LocationPermissionDialog extends StatelessWidget {
  final LocationPermissionType permissionType;
  final VoidCallback onGrant;
  final VoidCallback onDeny;

  const LocationPermissionDialog({
    super.key,
    required this.permissionType,
    required this.onGrant,
    required this.onDeny,
  });

  static void show(
    BuildContext context, {
    required LocationPermissionType permissionType,
    required VoidCallback onGrant,
    required VoidCallback onDeny,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => LocationPermissionDialog(
        permissionType: permissionType,
        onGrant: () {
          Navigator.pop(ctx);
          onGrant();
        },
        onDeny: () {
          Navigator.pop(ctx);
          onDeny();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isBackground = permissionType == LocationPermissionType.background;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isBackground ? Icons.my_location : Icons.location_on,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isBackground ? 'Allow All-The-Time Location?' : 'Location Access Required',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isBackground
                  ? 'PriBite Rider collects background location data to enable live GPS route tracking for customers and restaurant dispatch even when the app is closed or your phone screen is locked during active deliveries.'
                  : 'To receive delivery orders from nearby restaurants and provide turn-by-turn customer navigation, PriBite needs access to your device GPS location.',
              style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 14),

            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  _buildBenefitRow(Icons.check_circle, 'Live Order Allocation near your spot'),
                  const SizedBox(height: 6),
                  _buildBenefitRow(Icons.check_circle, 'Accurate Distance Payout Calculation'),
                  const SizedBox(height: 6),
                  _buildBenefitRow(Icons.check_circle, isBackground ? 'Continuous Tracking with Screen Off' : 'Turn-by-Turn Route Navigation'),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: onDeny,
          child: const Text('NOT NOW', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: onGrant,
          child: Text(
            isBackground ? 'ALLOW ALL THE TIME' : 'ALLOW WHILE USING APP',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildBenefitRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: AppColors.vegGreen, size: 16),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
      ],
    );
  }
}
