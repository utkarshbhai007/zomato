import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:ui/ui.dart';

class SupportResolutionDialog extends StatefulWidget {
  final String ticketId;
  final String? linkedOrderId;
  final Function(String disposition, String compensation, String remarks) onConfirm;

  const SupportResolutionDialog({
    super.key,
    required this.ticketId,
    this.linkedOrderId,
    required this.onConfirm,
  });

  static Future<bool?> show(
    BuildContext context, {
    required String ticketId,
    String? linkedOrderId,
    required Function(String disposition, String compensation, String remarks) onConfirm,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => SupportResolutionDialog(
        ticketId: ticketId,
        linkedOrderId: linkedOrderId,
        onConfirm: onConfirm,
      ),
    );
  }

  @override
  State<SupportResolutionDialog> createState() => _SupportResolutionDialogState();
}

class _SupportResolutionDialogState extends State<SupportResolutionDialog> {
  String _disposition = 'Customer query answered & resolved';
  String _compensation = 'No Compensation Required';
  final _remarksCtrl = TextEditingController();

  final List<String> _dispositions = [
    'Customer query answered & resolved',
    'Missing item confirmed & refunded',
    'Food quality issue investigated with restaurant',
    'Delivery delay compensated',
    'Rider dispute mediated & settled',
    'Policy violation warned & closed',
  ];

  final List<String> _compensations = [
    'No Compensation Required',
    'Full Refund to Original Source (Razorpay)',
    'Partial Item Refund to PriBite Wallet Balance',
    'Complimentary PriBite Pro Voucher / Coupon Code',
    'Rider Wait-Time Bonus credited',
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
            decoration: BoxDecoration(color: AppColors.vegGreen.withOpacity(0.12), shape: BoxShape.circle),
            child: const Icon(Icons.check_circle, color: AppColors.vegGreen, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Resolve Support Ticket (#${widget.ticketId})',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 480,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.linkedOrderId != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(6)),
                  child: Text('Linked Order: #${widget.linkedOrderId}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary)),
                ),
                const SizedBox(height: 12),
              ],
              const Text('RESOLUTION DISPOSITION *', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
              const SizedBox(height: 4),
              DropdownButtonFormField<String>(
                value: _disposition,
                isExpanded: true,
                decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                items: _dispositions.map((d) => DropdownMenuItem(value: d, child: Text(d, style: const TextStyle(fontSize: 12)))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _disposition = val);
                },
              ),
              const SizedBox(height: 14),

              const Text('CUSTOMER COMPENSATION DISPOSITION *', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
              const SizedBox(height: 4),
              DropdownButtonFormField<String>(
                value: _compensation,
                isExpanded: true,
                decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                items: _compensations.map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 12)))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _compensation = val);
                },
              ),
              const SizedBox(height: 14),

              const Text('MANDATORY AGENT AUDIT NOTES *', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
              const SizedBox(height: 4),
              TextField(
                controller: _remarksCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Enter incident resolution summary, merchant action, or reference...',
                  hintStyle: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('CANCEL'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.vegGreen),
          onPressed: () {
            final remarks = _remarksCtrl.text.trim().isNotEmpty ? _remarksCtrl.text.trim() : 'Resolved per standard operating procedure';
            widget.onConfirm(_disposition, _compensation, remarks);
            Navigator.pop(context, true);
          },
          child: const Text('CONFIRM RESOLUTION ➔', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
        ),
      ],
    );
  }
}
