import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:ui/ui.dart';

class CodCollectionDialog extends StatefulWidget {
  final int amountMinor;
  final String customerName;
  final VoidCallback onCollected;

  const CodCollectionDialog({
    super.key,
    required this.amountMinor,
    required this.customerName,
    required this.onCollected,
  });

  static Future<bool?> show(
    BuildContext context, {
    required int amountMinor,
    required String customerName,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => CodCollectionDialog(
        amountMinor: amountMinor,
        customerName: customerName,
        onCollected: () => Navigator.pop(ctx, true),
      ),
    );
  }

  @override
  State<CodCollectionDialog> createState() => _CodCollectionDialogState();
}

class _CodCollectionDialogState extends State<CodCollectionDialog> {
  bool _cashReceivedChecked = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.amber.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.payments_outlined, color: Colors.amber.shade900, size: 24),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text('Collect Cash On Delivery', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Please collect exact cash from customer before handing over the food package:',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
            decoration: BoxDecoration(
              color: AppColors.nonVegRed.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.nonVegRed.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                const Text('TOTAL CASH TO COLLECT', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.nonVegRed)),
                const SizedBox(height: 4),
                Text(
                  CurrencyFormatter.formatMinor(widget.amountMinor),
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppColors.nonVegRed),
                ),
                Text('Customer: ${widget.customerName}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          const SizedBox(height: 14),

          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('I have received the exact cash in hand', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            value: _cashReceivedChecked,
            activeColor: AppColors.vegGreen,
            onChanged: (v) => setState(() => _cashReceivedChecked = v ?? false),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('CANCEL', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: _cashReceivedChecked ? AppColors.vegGreen : Colors.grey.shade400,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: _cashReceivedChecked ? widget.onCollected : null,
          child: const Text('CONFIRM CASH COLLECTED ➔', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
        ),
      ],
    );
  }
}
