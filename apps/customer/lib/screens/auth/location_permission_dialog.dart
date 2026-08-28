import 'package:flutter/material.dart';
import 'package:ui/ui.dart';

class LocationPermissionDialog extends StatelessWidget {
  final VoidCallback onAllowLocation;
  final VoidCallback onManualAddress;

  const LocationPermissionDialog({
    super.key,
    required this.onAllowLocation,
    required this.onManualAddress,
  });

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onAllowLocation,
    required VoidCallback onManualAddress,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => LocationPermissionDialog(
        onAllowLocation: () {
          Navigator.pop(ctx);
          onAllowLocation();
        },
        onManualAddress: () {
          Navigator.pop(ctx);
          onManualAddress();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      contentPadding: const EdgeInsets.all(24),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.location_on,
              color: AppColors.primary,
              size: 44,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Enable Device Location',
            style: AppTypography.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          const Text(
            'We use your location to show available restaurants in your area, calculate accurate delivery times, and guide the rider to your doorstep.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          AppButton(
            text: 'ALLOW LOCATION ACCESS',
            onPressed: onAllowLocation,
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: onManualAddress,
            child: const Text(
              'Enter Address Manually',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
