import 'package:flutter/material.dart';
import 'package:core/core.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class StatusChip extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;

  const StatusChip({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  factory StatusChip.orderStatus(OrderStatus status) {
    Color bg;
    Color fg;
    String title = status.toValue().replaceAll('_', ' ').toUpperCase();

    switch (status) {
      case OrderStatus.placed:
        bg = AppColors.infoBlue.withOpacity(0.15);
        fg = AppColors.infoBlue;
        break;
      case OrderStatus.accepted:
      case OrderStatus.preparing:
      case OrderStatus.readyForPickup:
        bg = AppColors.warningOrange.withOpacity(0.15);
        fg = AppColors.warningOrange;
        break;
      case OrderStatus.riderAssigned:
      case OrderStatus.pickedUp:
      case OrderStatus.onTheWay:
        bg = AppColors.primaryLight;
        fg = AppColors.primary;
        break;
      case OrderStatus.delivered:
      case OrderStatus.closed:
        bg = AppColors.successGreen.withOpacity(0.15);
        fg = AppColors.successGreen;
        break;
      case OrderStatus.cancelled:
      case OrderStatus.deliveryIssue:
        bg = AppColors.nonVegRed.withOpacity(0.15);
        fg = AppColors.nonVegRed;
        break;
    }

    return StatusChip(label: title, backgroundColor: bg, textColor: fg);
  }

  factory StatusChip.vegBadge(bool isVeg) {
    return StatusChip(
      label: isVeg ? 'VEG' : 'NON-VEG',
      backgroundColor: isVeg ? AppColors.vegGreen.withOpacity(0.12) : AppColors.nonVegRed.withOpacity(0.12),
      textColor: isVeg ? AppColors.vegGreen : AppColors.nonVegRed,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: AppTypography.bodySmall.copyWith(
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }
}
