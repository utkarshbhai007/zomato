import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';

class WebOrderTrackingModal extends StatefulWidget {
  final OrderModel order;
  final VoidCallback onCancelOrder;

  const WebOrderTrackingModal({
    super.key,
    required this.order,
    required this.onCancelOrder,
  });

  static Future<void> show(
    BuildContext context, {
    required OrderModel order,
    required VoidCallback onCancelOrder,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => WebOrderTrackingModal(
        order: order,
        onCancelOrder: onCancelOrder,
      ),
    );
  }

  @override
  State<WebOrderTrackingModal> createState() => _WebOrderTrackingModalState();
}

class _WebOrderTrackingModalState extends State<WebOrderTrackingModal> {
  late OrderStatus _currentStatus;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.order.status;
  }

  void _simulateNextStage() {
    setState(() {
      if (_currentStatus == OrderStatus.placed) {
        _currentStatus = OrderStatus.preparing;
      } else if (_currentStatus == OrderStatus.preparing) {
        _currentStatus = OrderStatus.onTheWay;
      } else if (_currentStatus == OrderStatus.onTheWay) {
        _currentStatus = OrderStatus.delivered;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 600,
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: AppColors.vegGreen.withOpacity(0.12), shape: BoxShape.circle),
                        child: const Icon(Icons.delivery_dining, color: AppColors.vegGreen, size: 22),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Order #${widget.order.id}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, fontFamily: 'monospace')),
                          const Text('Live Delivery Tracking & Telematics', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        ],
                      ),
                    ],
                  ),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
              const Divider(height: 24),

              // OTP & ETA Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E3A8A), Color(0xFF1E1B4B)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('ESTIMATED ARRIVAL', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(
                          _currentStatus == OrderStatus.delivered ? 'Delivered!' : '25 - 30 Mins',
                          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          const Text('DELIVERY OTP', style: TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          const Text(
                            '4291',
                            style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 18, fontFamily: 'monospace', letterSpacing: 2),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 4-Stage Fulfillment Pipeline
              const Text('ORDER FULFILLMENT STATUS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              _buildTimelineTile(
                title: 'Order Confirmed & Placed',
                subtitle: 'Restaurant has accepted your order request.',
                isDone: true,
                isActive: _currentStatus == OrderStatus.placed,
              ),
              _buildTimelineTile(
                title: 'Kitchen Cooking & Preparing',
                subtitle: 'Chef is freshly preparing your dishes.',
                isDone: _currentStatus == OrderStatus.preparing || _currentStatus == OrderStatus.onTheWay || _currentStatus == OrderStatus.delivered,
                isActive: _currentStatus == OrderStatus.preparing,
              ),
              _buildTimelineTile(
                title: 'Delivery Partner On The Way',
                subtitle: 'Rohan Sharma (EV Scooter KA-01-EQ-9876) picked up order.',
                isDone: _currentStatus == OrderStatus.onTheWay || _currentStatus == OrderStatus.delivered,
                isActive: _currentStatus == OrderStatus.onTheWay,
              ),
              _buildTimelineTile(
                title: 'Delivered at Doorstep',
                subtitle: 'Enjoy your hot & delicious meal!',
                isDone: _currentStatus == OrderStatus.delivered,
                isActive: _currentStatus == OrderStatus.delivered,
                isLast: true,
              ),
              const Divider(height: 24),

              // Courier Details
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: AppColors.primary,
                      radius: 20,
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Rohan Sharma (Courier Partner)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          SizedBox(height: 2),
                          Text('⭐ 4.9 Rating • EV Scooter (KA-01-EQ-9876)', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.phone, color: AppColors.vegGreen),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Calling Courier: +91 98765 43210...')),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Actions Row
              Row(
                children: [
                  if (_currentStatus != OrderStatus.delivered)
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: _simulateNextStage,
                        child: const Text('SIMULATE NEXT STAGE ➔', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                      ),
                    ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.nonVegRed,
                        side: const BorderSide(color: AppColors.nonVegRed),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () {
                        widget.onCancelOrder();
                        Navigator.pop(context);
                      },
                      child: const Text('CANCEL ORDER', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimelineTile({
    required String title,
    required String subtitle,
    required bool isDone,
    required bool isActive,
    bool isLast = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: isDone ? AppColors.vegGreen : (isActive ? AppColors.primary : Colors.grey.shade300),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isDone ? Icons.check : (isActive ? Icons.circle : Icons.circle_outlined),
                color: Colors.white,
                size: 12,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 32,
                color: isDone ? AppColors.vegGreen : Colors.grey.shade300,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: isDone || isActive ? AppColors.textPrimary : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
