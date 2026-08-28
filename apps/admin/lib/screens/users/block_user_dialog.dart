import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:ui/ui.dart';

class BlockUserDialog extends StatefulWidget {
  final String userName;
  final String userPhone;
  final bool isCurrentlyBlocked;
  final Function(String reason) onConfirm;

  const BlockUserDialog({
    super.key,
    required this.userName,
    required this.userPhone,
    this.isCurrentlyBlocked = false,
    required this.onConfirm,
  });

  static Future<bool?> show(
    BuildContext context, {
    required String userName,
    required String userPhone,
    bool isCurrentlyBlocked = false,
    required Function(String reason) onConfirm,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => BlockUserDialog(
        userName: userName,
        userPhone: userPhone,
        isCurrentlyBlocked: isCurrentlyBlocked,
        onConfirm: onConfirm,
      ),
    );
  }

  @override
  State<BlockUserDialog> createState() => _BlockUserDialogState();
}

class _BlockUserDialogState extends State<BlockUserDialog> {
  String _selectedReason = 'Abusive behavior towards riders/support';
  final _remarksController = TextEditingController();

  final List<String> _blockReasons = [
    'Abusive behavior towards riders/support',
    'Repeated fake / fraudulent COD order rejections',
    'Suspicious payment chargebacks / refund abuse',
    'Account takeover / compromised credentials',
    'Multiple account policy violation',
    'Other compliance violation',
  ];

  @override
  void dispose() {
    _remarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isUnblocking = widget.isCurrentlyBlocked;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isUnblocking ? AppColors.vegGreen.withOpacity(0.1) : AppColors.nonVegRed.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isUnblocking ? Icons.lock_open : Icons.block,
              color: isUnblocking ? AppColors.vegGreen : AppColors.nonVegRed,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            isUnblocking ? 'Unblock Customer Account' : 'Block / Suspend Customer',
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
              isUnblocking
                  ? 'Are you sure you want to restore ordering access for ${widget.userName} (${widget.userPhone})?'
                  : 'Blocking will immediately revoke active sessions, cancel in-flight orders, and restrict ${widget.userName} (${widget.userPhone}) from placing new orders.',
              style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, height: 1.4),
            ),
            const SizedBox(height: 16),

            if (!isUnblocking) ...[
              const Text('PRIMARY REASON FOR SUSPENSION *', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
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
                    items: _blockReasons.map((r) => DropdownMenuItem(value: r, child: Text(r, style: const TextStyle(fontSize: 12)))).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedReason = val);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text('INTERNAL AUDIT REMARKS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
              const SizedBox(height: 6),
              TextField(
                controller: _remarksController,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Enter specific ticket/incident ID or evidence...',
                  hintStyle: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('CANCEL', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: isUnblocking ? AppColors.vegGreen : AppColors.nonVegRed,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: () {
            final reason = isUnblocking
                ? 'Unblocked by admin'
                : '$_selectedReason (${_remarksController.text.trim()})';
            widget.onConfirm(reason);
            Navigator.pop(context, true);
          },
          child: Text(
            isUnblocking ? 'UNBLOCK USER ➔' : 'CONFIRM BLOCK ➔',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
      ],
    );
  }
}
