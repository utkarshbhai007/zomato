import 'package:flutter/material.dart';
import 'package:core/core.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';
import 'app_button.dart';

/// 1. Standard Loading State Widget with optional informative message
class LoadingStateWidget extends StatelessWidget {
  final String message;

  const LoadingStateWidget({
    super.key,
    this.message = 'Loading tasty food near you...',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 44,
              height: 44,
              child: CircularProgressIndicator(
                strokeWidth: 3.5,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              message,
              style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// 2. Multi-Item Skeleton Shimmer List for Network-Heavy Screens
class SkeletonLoaderWidget extends StatelessWidget {
  final int itemCount;

  const SkeletonLoaderWidget({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemBuilder: (context, index) => Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.lg),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: AppRadii.lg,
          boxShadow: AppShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image skeleton
            Container(
              height: 140,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: AppRadii.md,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            // Title skeleton
            Container(
              height: 18,
              width: 180,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: AppRadii.sm,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            // Subtitle skeleton
            Container(
              height: 14,
              width: 120,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: AppRadii.sm,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 3. Offline State Widget when Network Disconnects
class OfflineStateWidget extends StatelessWidget {
  final VoidCallback onRetry;

  const OfflineStateWidget({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: const BoxDecoration(
                color: Color(0xFFF3F4F6),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.wifi_off_rounded, size: 52, color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'No Internet Connection',
              style: AppTypography.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Please check your network settings and try reconnecting.',
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              text: 'Retry Connection',
              icon: Icons.refresh_rounded,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

/// 4. Permission Denied State Widget (Location, Camera, Notifications)
class PermissionDeniedStateWidget extends StatelessWidget {
  final String permissionName;
  final String rationale;
  final VoidCallback onOpenSettings;

  const PermissionDeniedStateWidget({
    super.key,
    required this.permissionName,
    required this.rationale,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.lock_outline_rounded, size: 52, color: AppColors.primary),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              '$permissionName Permission Needed',
              style: AppTypography.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              rationale,
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              text: 'Open App Settings',
              icon: Icons.settings,
              onPressed: onOpenSettings,
            ),
          ],
        ),
      ),
    );
  }
}

/// 5. User-Friendly Error State Widget with Automatic Error Sanitization
class ErrorStateWidget extends StatelessWidget {
  final dynamic error;
  final String? customMessage;
  final VoidCallback? onRetry;

  const ErrorStateWidget({
    super.key,
    this.error,
    this.customMessage,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final displayMessage = customMessage ?? ErrorSanitizer.toUserFriendlyMessage(error);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: const BoxDecoration(
                color: Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.error_outline_rounded, size: 52, color: AppColors.error),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'Oops! Something Went Wrong',
              style: AppTypography.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              displayMessage,
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                text: 'Try Again',
                icon: Icons.refresh_rounded,
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
