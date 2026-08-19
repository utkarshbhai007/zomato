import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';

class OrderTrackingScreen extends StatelessWidget {
  final OrderModel order;
  final Function(OrderStatus) onSimulateNextState;

  const OrderTrackingScreen({
    super.key,
    required this.order,
    required this.onSimulateNextState,
  });

  @override
  Widget build(BuildContext context) {
    final nextStates = order.status.allowedNextStates;

    return Scaffold(
      appBar: AppBar(
        title: Text('Track Order #${order.id.length > 6 ? order.id.substring(order.id.length - 6) : order.id}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Header Card
            Card(
              color: AppColors.primaryLight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            'STATUS',
                            style: AppTypography.bodySmall.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        StatusChip.orderStatus(order.status),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _getStatusDescription(order.status),
                      style: AppTypography.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    const Text('Estimated Delivery: 25-30 Mins', style: AppTypography.bodyMedium),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Live Simulation Controls for testing workflow
            if (nextStates.isNotEmpty) ...[
              const Text('DEVELOPER SIMULATION CONTROLS', style: AppTypography.bodySmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: nextStates.map((next) => SizedBox(
                  width: 180,
                  child: AppButton(
                    text: 'Move to ${next.name}',
                    variant: AppButtonVariant.secondary,
                    onPressed: () => onSimulateNextState(next),
                  ),
                )).toList(),
              ),
              const SizedBox(height: 20),
            ],

            // Restaurant info
            Text(order.restaurantName, style: AppTypography.titleLarge),
            Text('${order.items.length} items • ${CurrencyFormatter.formatMinor(order.grandTotalMinor)}', style: AppTypography.bodyMedium),
            const Divider(height: 32),

            // Order Timeline
            const Text('DELIVERY TIMELINE', style: AppTypography.titleMedium),
            const SizedBox(height: 12),
            _buildTimelineStep('Order Placed', 'Server verified order details', isDone: true),
            _buildTimelineStep('Restaurant Accepted', 'Kitchen started preparing your food', isDone: _isAtLeast(order.status, OrderStatus.accepted)),
            _buildTimelineStep('Food Preparing', 'Chef is cooking your fresh meal', isDone: _isAtLeast(order.status, OrderStatus.preparing)),
            _buildTimelineStep('Ready for Pickup', 'Rider assigned & arriving at restaurant', isDone: _isAtLeast(order.status, OrderStatus.readyForPickup)),
            _buildTimelineStep('Picked Up & On the Way', 'Rider is carrying your hot meal', isDone: _isAtLeast(order.status, OrderStatus.pickedUp)),
            _buildTimelineStep('Delivered', 'Enjoy your meal!', isDone: order.status == OrderStatus.delivered),
          ],
        ),
      ),
    );
  }

  bool _isAtLeast(OrderStatus current, OrderStatus target) {
    final order = [
      OrderStatus.placed,
      OrderStatus.accepted,
      OrderStatus.preparing,
      OrderStatus.readyForPickup,
      OrderStatus.riderAssigned,
      OrderStatus.pickedUp,
      OrderStatus.onTheWay,
      OrderStatus.delivered,
    ];
    return order.indexOf(current) >= order.indexOf(target);
  }

  String _getStatusDescription(OrderStatus status) {
    switch (status) {
      case OrderStatus.placed:
        return 'Order Placed! Waiting for restaurant response.';
      case OrderStatus.accepted:
        return 'Restaurant Accepted! Preparing order.';
      case OrderStatus.preparing:
        return 'Food is being prepared with care.';
      case OrderStatus.readyForPickup:
        return 'Food is ready! Waiting for rider pickup.';
      case OrderStatus.riderAssigned:
      case OrderStatus.pickedUp:
      case OrderStatus.onTheWay:
        return 'Delivery partner is on the way with your food!';
      case OrderStatus.delivered:
        return 'Order Delivered! Thank you for ordering.';
      case OrderStatus.cancelled:
        return 'Order Cancelled.';
      default:
        return 'Processing order...';
    }
  }

  Widget _buildTimelineStep(String title, String subtitle, {required bool isDone}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isDone ? Icons.check_circle : Icons.radio_button_unchecked,
            color: isDone ? AppColors.successGreen : AppColors.textMuted,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.titleMedium.copyWith(
                    color: isDone ? AppColors.textPrimary : AppColors.textMuted,
                  ),
                ),
                Text(subtitle, style: AppTypography.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
