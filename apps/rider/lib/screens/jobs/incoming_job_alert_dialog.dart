import 'dart:async';
import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';

class IncomingJobAlertDialog extends StatefulWidget {
  final OrderModel order;
  final int payoutMinor;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const IncomingJobAlertDialog({
    super.key,
    required this.order,
    this.payoutMinor = 4800, // ₹48 default payout (₹32 base + ₹16 surge)
    required this.onAccept,
    required this.onReject,
  });

  static void show(
    BuildContext context, {
    required OrderModel order,
    int payoutMinor = 4800,
    required VoidCallback onAccept,
    required VoidCallback onReject,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => IncomingJobAlertDialog(
        order: order,
        payoutMinor: payoutMinor,
        onAccept: () {
          Navigator.pop(ctx);
          onAccept();
        },
        onReject: () {
          Navigator.pop(ctx);
          onReject();
        },
      ),
    );
  }

  @override
  State<IncomingJobAlertDialog> createState() => _IncomingJobAlertDialogState();
}

class _IncomingJobAlertDialogState extends State<IncomingJobAlertDialog> {
  int _secondsRemaining = 45;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsRemaining > 1) {
        setState(() => _secondsRemaining--);
      } else {
        _timer?.cancel();
        widget.onReject(); // Auto-reject on timeout
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCod = widget.order.paymentMethod == PaymentMethod.cod;
    final totalItems = widget.order.items.fold(0, (sum, i) => sum + i.quantity);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header with Timer badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.delivery_dining, size: 16, color: AppColors.primary),
                      SizedBox(width: 4),
                      Text('NEW DELIVERY JOB', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _secondsRemaining <= 10 ? AppColors.nonVegRed.withOpacity(0.1) : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.timer, size: 14, color: _secondsRemaining <= 10 ? AppColors.nonVegRed : Colors.grey.shade700),
                      const SizedBox(width: 4),
                      Text('${_secondsRemaining}s', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: _secondsRemaining <= 10 ? AppColors.nonVegRed : Colors.grey.shade800)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Progress countdown bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: _secondsRemaining / 45.0,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(_secondsRemaining <= 10 ? AppColors.nonVegRed : AppColors.primary),
                minHeight: 4,
              ),
            ),
            const SizedBox(height: 16),

            // Guaranteed Payout Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.vegGreen.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.vegGreen.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('GUARANTEED TRIP PAYOUT', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.vegGreen)),
                      SizedBox(height: 2),
                      Text('Base ₹32 + Surge Incentive ₹16', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    ],
                  ),
                  Text(
                    CurrencyFormatter.formatMinor(widget.payoutMinor),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.vegGreen),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Pickup Restaurant Details
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.storefront, color: AppColors.primary, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.order.restaurantName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 2),
                      const Text('1.2 km away • ~5 mins to pickup spot', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.only(left: 10),
              child: SizedBox(height: 16, child: VerticalDivider(color: Colors.grey, thickness: 1)),
            ),

            // Dropoff Customer Details
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_pin, color: AppColors.vegGreen, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.order.deliveryAddress.formattedAddress, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      const Text('Total Trip Distance: 4.5 km (~18 mins)', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),

            // Order summary pills
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('$totalItems Items (${CurrencyFormatter.formatMinor(widget.order.grandTotalMinor)})', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isCod ? AppColors.nonVegRed.withOpacity(0.1) : AppColors.vegGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    isCod ? '💵 Collect COD: ${CurrencyFormatter.formatMinor(widget.order.grandTotalMinor)}' : '💳 Prepaid Online',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isCod ? AppColors.nonVegRed : AppColors.vegGreen),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: widget.onReject,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(color: Colors.grey.shade400),
                    ),
                    child: const Text('PASS / REJECT', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary, fontSize: 12)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.vegGreen,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: widget.onAccept,
                    child: const Text('ACCEPT JOB (₹48) ➔', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
