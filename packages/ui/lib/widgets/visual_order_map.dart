import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:core/core.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Interactive visual order GPS delivery tracking simulation widget.
class VisualOrderMapWidget extends StatefulWidget {
  final OrderStatus status;
  final String restaurantName;
  final String customerAddress;
  final String? riderName;
  final double height;

  const VisualOrderMapWidget({
    super.key,
    required this.status,
    required this.restaurantName,
    required this.customerAddress,
    this.riderName,
    this.height = 220,
  });

  @override
  State<VisualOrderMapWidget> createState() => _VisualOrderMapWidgetState();
}

class _VisualOrderMapWidgetState extends State<VisualOrderMapWidget> with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  double _getProgress() {
    switch (widget.status) {
      case OrderStatus.placed:
        return 0.05;
      case OrderStatus.accepted:
        return 0.15;
      case OrderStatus.preparing:
        return 0.30;
      case OrderStatus.readyForPickup:
      case OrderStatus.riderAssigned:
        return 0.45;
      case OrderStatus.pickedUp:
        return 0.65;
      case OrderStatus.onTheWay:
        return 0.85;
      case OrderStatus.delivered:
      case OrderStatus.closed:
        return 1.0;
      case OrderStatus.deliveryIssue:
        return 0.85;
      case OrderStatus.cancelled:
      default:
        return 0.0;
    }
  }

  String _getEtaText() {
    switch (widget.status) {
      case OrderStatus.placed:
        return 'Estimated: 35-40 mins';
      case OrderStatus.accepted:
      case OrderStatus.preparing:
        return 'Cooking fresh: 25-30 mins';
      case OrderStatus.readyForPickup:
      case OrderStatus.riderAssigned:
        return 'Rider arriving at restaurant: 15-20 mins';
      case OrderStatus.pickedUp:
      case OrderStatus.onTheWay:
        return 'Rider on the way: 8-12 mins';
      case OrderStatus.deliveryIssue:
        return 'Delivery issue reported. Support assisting.';
      case OrderStatus.delivered:
      case OrderStatus.closed:
        return 'Order Delivered! 🎉';
      case OrderStatus.cancelled:
      default:
        return 'Order Cancelled';
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _getProgress();

    return Container(
      height: widget.height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFE5E9F0),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Simulated Map Grid Background
          Positioned.fill(
            child: CustomPaint(
              painter: _MapGridPainter(progress: progress),
            ),
          ),

          // Top ETA Pill Badge
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.timer_outlined, size: 16, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Text(
                        _getEtaText(),
                        style: AppTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.successGreen,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      AnimatedBuilder(
                        animation: _animController,
                        builder: (_, __) => Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.6 + 0.4 * _animController.value),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'LIVE GPS',
                        style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Restaurant Pin (Left)
          Positioned(
            left: 20,
            bottom: 40,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 3)),
                    ],
                  ),
                  child: const Icon(Icons.restaurant, color: Colors.white, size: 20),
                ),
                const SizedBox(height: 4),
                Container(
                  constraints: const BoxConstraints(maxWidth: 100),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    widget.restaurantName,
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),

          // Customer Pin (Right)
          Positioned(
            right: 20,
            bottom: 40,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.successGreen,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: AppColors.successGreen.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 3)),
                    ],
                  ),
                  child: const Icon(Icons.home, color: Colors.white, size: 20),
                ),
                const SizedBox(height: 4),
                Container(
                  constraints: const BoxConstraints(maxWidth: 100),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'Your Address',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),

          // Moving Rider Bike Pin (Interpolated between Restaurant and Customer)
          AnimatedPositioned(
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeInOut,
            left: 50 + progress * 180,
            bottom: 60 + math.sin(progress * math.pi) * 30,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primary, width: 2),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: Icon(Icons.two_wheeler, color: AppColors.primary, size: 24),
                ),
                if (widget.riderName != null) ...[
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      widget.riderName!,
                      style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  final double progress;

  _MapGridPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final bgRoadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final roadBorderPaint = Paint()
      ..color = Colors.grey.shade400
      ..strokeWidth = 16
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final activeRoadPaint = Paint()
      ..color = AppColors.primary.withOpacity(0.7)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(40, size.height - 60);
    path.cubicTo(
      size.width * 0.35,
      size.height - 120,
      size.width * 0.65,
      size.height - 20,
      size.width - 40,
      size.height - 60,
    );

    // Draw base road
    canvas.drawPath(path, roadBorderPaint);
    canvas.drawPath(path, bgRoadPaint);

    // Draw active progress path
    final activePath = Path();
    final metrics = path.computeMetrics().toList();
    if (metrics.isNotEmpty) {
      final metric = metrics.first;
      final extract = metric.extractPath(0, metric.length * progress);
      canvas.drawPath(extract, activeRoadPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MapGridPainter oldDelegate) => oldDelegate.progress != progress;
}
