import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:ui/ui.dart';

class OrderCancellationDialog extends StatefulWidget {
  final String orderId;
  final int grandTotalMinor;
  final Function(String reason, String refundType, String remarks) onConfirm;

  const OrderCancellationDialog({
    super.key,
    required this.orderId,
    required this.grandTotalMinor,
    required this.onConfirm,
  });

  static Future<bool?> show(
    BuildContext context, {
    required String orderId,
    required int grandTotalMinor,
    required Function(String reason, String refundType, String remarks) onConfirm,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => OrderCancellationDialog(
        orderId: orderId,
        grandTotalMinor: grandTotalMinor,
        onConfirm: onConfirm,
      ),
    );
  }

  @override
  State<OrderCancellationDialog> createState() => _OrderCancellationDialogState();
}

class _OrderCancellationDialogState extends State<OrderCancellationDialog> {
  String _selectedReason = 'Merchant kitchen equipment breakdown / unable to fulfill';
  String _refundType = 'Full Refund to Original Payment Source (Razorpay/Card)';
  final _remarksCtrl = TextEditingController();

  final List<String> _cancellationReasons = [
    'Merchant kitchen equipment breakdown / unable to fulfill',
    'Customer unreachable / incorrect delivery address',
    'Severe weather / no delivery partner available',
    'Fraudulent payment / security flag detected',
    'Duplicate order placed by customer in error',
    'Other operational emergency',
  ];

  final List<String> _refundOptions = [
    'Full Refund to Original Payment Source (Razorpay/Card)',
    'Instant Credit to Customer PriBite Wallet Balance',
    'No Refund (Order already prepared & dispatched per policy)',
  ];

  @override
  void dispose() {
    _remarksCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.nonVegRed.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.cancel, color: AppColors.nonVegRed, size: 22),
          ),
          const SizedBox(width: 12),
          Text(
            'Emergency Order Cancellation (#${widget.orderId})',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Cancelling this order (${CurrencyFormatter.formatMinor(widget.grandTotalMinor)}) will immediately notify the kitchen, release the delivery courier, and initiate customer settlement.',
              style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, height: 1.4),
            ),
            const SizedBox(height: 16),

            const Text('PRIMARY CANCELLATION REASON *', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _selectedReason,
                  items: _cancellationReasons.map((r) => DropdownMenuItem(value: r, child: Text(r, style: const TextStyle(fontSize: 12)))).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedReason = val);
                  },
                ),
              ),
            ),
            const SizedBox(height: 14),

            const Text('CUSTOMER REFUND DISPOSITION *', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _refundType,
                  items: _refundOptions.map((opt) => DropdownMenuItem(value: opt, child: Text(opt, style: const TextStyle(fontSize: 12)))).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _refundType = val);
                  },
                ),
              ),
            ),
            const SizedBox(height: 14),

            const Text('MANDATORY ADMIN AUDIT REMARKS *', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            TextField(
              controller: _remarksCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'Enter incident notes, authorization ID, or support ticket reference...',
                hintStyle: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('DISMISS', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.nonVegRed,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: () {
            final remarks = _remarksCtrl.text.trim().isNotEmpty
                ? _remarksCtrl.text.trim()
                : 'Cancelled via Admin Operations Console';
            widget.onConfirm(_selectedReason, _refundType, remarks);
            Navigator.pop(context, true);
          },
          child: const Text(
            'CONFIRM CANCELLATION & REFUND ➔',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
      ],
    );
  }
}
