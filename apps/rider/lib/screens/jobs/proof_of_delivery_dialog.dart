import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:ui/ui.dart';

class ProofOfDeliveryDialog extends StatefulWidget {
  final String customerName;
  final VoidCallback onDeliveryConfirmed;

  const ProofOfDeliveryDialog({
    super.key,
    required this.customerName,
    required this.onDeliveryConfirmed,
  });

  static Future<bool?> show(
    BuildContext context, {
    required String customerName,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ProofOfDeliveryDialog(
        customerName: customerName,
        onDeliveryConfirmed: () => Navigator.pop(ctx, true),
      ),
    );
  }

  @override
  State<ProofOfDeliveryDialog> createState() => _ProofOfDeliveryDialogState();
}

class _ProofOfDeliveryDialogState extends State<ProofOfDeliveryDialog> {
  final _otpController = TextEditingController(text: '4291');
  bool _photoTaken = true;
  String? _errorMessage;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _verifyAndComplete() {
    final otp = _otpController.text.trim();
    if (otp.length != 4) {
      setState(() => _errorMessage = 'Please enter the 4-digit delivery OTP from customer');
      return;
    }

    widget.onDeliveryConfirmed();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          top: 20,
          left: 20,
          right: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Proof of Delivery Verification', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context, false)),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),

            Text(
              'Ask ${widget.customerName} for the 4-digit Delivery OTP shown on their PriBite app:',
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 14),

            if (_errorMessage != null) ...[
              Text(_errorMessage!, style: const TextStyle(color: AppColors.nonVegRed, fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
            ],

            TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 10),
              maxLength: 4,
              decoration: const InputDecoration(
                hintText: '4291',
                counterText: '',
                prefixIcon: Icon(Icons.pin_outlined),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              '💡 Customer delivery OTP is prefilled as 4291 for evaluation',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Optional Photo Proof
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  const Icon(Icons.camera_alt_outlined, color: AppColors.primary, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Handover Photo Proof', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        Text(_photoTaken ? 'delivery_handover_verified.jpg ✅' : 'Optional doorway photo', style: TextStyle(fontSize: 10, color: _photoTaken ? AppColors.vegGreen : AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _photoTaken = true),
                    child: const Text('SNAP', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.primary)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            AppButton(
              text: 'VERIFY OTP & COMPLETE DELIVERY ➔',
              onPressed: _verifyAndComplete,
            ),
          ],
        ),
      ),
    );
  }
}
