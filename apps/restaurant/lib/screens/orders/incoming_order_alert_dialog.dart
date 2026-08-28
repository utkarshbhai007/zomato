import 'dart:async';
import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';

class IncomingOrderAlertDialog extends StatefulWidget {
  final OrderModel order;
  final Function(int prepMinutes) onAccept;
  final Function(String reason) onReject;

  const IncomingOrderAlertDialog({
    super.key,
    required this.order,
    required this.onAccept,
    required this.onReject,
  });

  static Future<void> show(
    BuildContext context, {
    required OrderModel order,
    required Function(int prepMinutes) onAccept,
    required Function(String reason) onReject,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => IncomingOrderAlertDialog(
        order: order,
        onAccept: (mins) {
          Navigator.pop(ctx);
          onAccept(mins);
        },
        onReject: (reason) {
          Navigator.pop(ctx);
          onReject(reason);
        },
      ),
    );
  }

  @override
  State<IncomingOrderAlertDialog> createState() => _IncomingOrderAlertDialogState();
}

class _IncomingOrderAlertDialogState extends State<IncomingOrderAlertDialog> {
  int _prepMinutes = 25;
  int _secondsRemaining = 120;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsRemaining > 0) {
        if (mounted) setState(() => _secondsRemaining--);
      } else {
        _timer?.cancel();
        widget.onReject('Auto-Rejected: SLA Timeout (120s)');
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _showRejectReasonDialog() {
    String selectedReason = 'Item Out of Stock';
    final reasons = [
      'Item Out of Stock',
      'Kitchen at Max Capacity',
      'Closing Early',
      'Custom Cooking Request Unavailable',
      'Printer / Technical Issue',
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDState) => AlertDialog(
          title: const Text('Reject Incoming Order'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Select official cancellation reason:', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedReason,
                isExpanded: true,
                items: reasons.map((r) => DropdownMenuItem(value: r, child: Text(r, style: const TextStyle(fontSize: 12)))).toList(),
                onChanged: (val) => setDState(() => selectedReason = val!),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.nonVegRed),
              onPressed: () {
                Navigator.pop(ctx);
                widget.onReject(selectedReason);
              },
              child: const Text('CONFIRM REJECT', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentPadding: const EdgeInsets.all(20),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle),
                child: const Icon(Icons.notifications_active, color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 10),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('NEW ORDER RECEIVED!', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.primary)),
                  Text('Action required (< 2 mins SLA)', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _secondsRemaining < 30 ? AppColors.nonVegRed.withOpacity(0.1) : AppColors.primaryLight,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '${_secondsRemaining}s',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: _secondsRemaining < 30 ? AppColors.nonVegRed : AppColors.primary,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Order #${widget.order.id.substring(0, widget.order.id.length.clamp(0, 8))}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                Text(
                  CurrencyFormatter.formatMinor(widget.order.grandTotalMinor),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.primary),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.order.paymentMethod.name.toUpperCase()} • ${widget.order.items.length} items',
              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.bold),
            ),
            const Divider(height: 16),

            // Items List
            ...widget.order.items.map((i) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${i.quantity}x ${i.item.name}', style: const TextStyle(fontSize: 12)),
                      Text(CurrencyFormatter.formatMinor(i.itemTotalMinor), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    ],
                  ),
                )),

            if (widget.order.deliveryInstructions != null && widget.order.deliveryInstructions!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.note, color: AppColors.primary, size: 14),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text('Customer Note: "${widget.order.deliveryInstructions}"',
                          style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: AppColors.primary)),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),
            const Text('Set Kitchen Preparation Time:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [15, 20, 25, 35, 45].map((mins) {
                final isSel = _prepMinutes == mins;
                return ChoiceChip(
                  label: Text('$mins m', style: TextStyle(fontSize: 11, color: isSel ? Colors.white : AppColors.textPrimary)),
                  selected: isSel,
                  selectedColor: AppColors.primary,
                  onSelected: (sel) {
                    if (sel) setState(() => _prepMinutes = mins);
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.nonVegRed),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: _showRejectReasonDialog,
                child: const Text('REJECT ORDER', style: TextStyle(color: AppColors.nonVegRed, fontWeight: FontWeight.bold, fontSize: 11)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.vegGreen,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () => widget.onAccept(_prepMinutes),
                child: const Text('ACCEPT ORDER ➔', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
