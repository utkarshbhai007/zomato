import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:ui/ui.dart';

class SettlementSlipModel {
  final String settlementId;
  final String beneficiaryName;
  final String beneficiaryType; // 'Restaurant Partner', 'Rider Partner'
  final String beneficiaryId;
  final String bankName;
  final String accountNumber;
  final String ifscCode;
  final String utrNumber;
  final int grossAmountMinor;
  final int commissionDeductionMinor;
  final int taxDeductionMinor;
  final int codDeductionMinor;
  final int netPayableMinor;
  final DateTime processedAt;
  final String status; // 'PROCESSED', 'PENDING'

  const SettlementSlipModel({
    required this.settlementId,
    required this.beneficiaryName,
    required this.beneficiaryType,
    required this.beneficiaryId,
    required this.bankName,
    required this.accountNumber,
    required this.ifscCode,
    required this.utrNumber,
    required this.grossAmountMinor,
    this.commissionDeductionMinor = 0,
    this.taxDeductionMinor = 0,
    this.codDeductionMinor = 0,
    required this.netPayableMinor,
    required this.processedAt,
    this.status = 'PROCESSED',
  });
}

class SettlementSlipModal extends StatelessWidget {
  final SettlementSlipModel slip;

  const SettlementSlipModal({
    super.key,
    required this.slip,
  });

  static void show(BuildContext context, {required SettlementSlipModel slip}) {
    showDialog(
      context: context,
      builder: (ctx) => SettlementSlipModal(slip: slip),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 540,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle),
                        child: const Icon(Icons.receipt_long, color: AppColors.primary, size: 22),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('BANK SETTLEMENT ADVICE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15), overflow: TextOverflow.ellipsis),
                            Text('Ref #${slip.settlementId}', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary, fontFamily: 'monospace'), overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.vegGreen.withOpacity(0.12), borderRadius: BorderRadius.circular(6)),
                  child: Text(slip.status, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: AppColors.vegGreen)),
                ),
              ],
            ),
            const Divider(height: 24),

            // Beneficiary & Bank Section
            Card(
              elevation: 0,
              color: const Color(0xFFF9FAFB),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade200)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('BENEFICIARY ACCOUNT DETAILS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: AppColors.textSecondary)),
                    const SizedBox(height: 6),
                    _buildDetailRow('Beneficiary', '${slip.beneficiaryName} (${slip.beneficiaryType})'),
                    _buildDetailRow('Bank / Branch', slip.bankName),
                    _buildDetailRow('Account Number', slip.accountNumber),
                    _buildDetailRow('IFSC Code', slip.ifscCode),
                    _buildDetailRow('Bank UTR Ref No', slip.utrNumber, isHighlighted: true),
                    _buildDetailRow('Settlement Date', '${slip.processedAt.day}/${slip.processedAt.month}/${slip.processedAt.year} • ${slip.processedAt.hour}:${slip.processedAt.minute.toString().padLeft(2, '0')}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Financial Breakdown Ledger
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade200)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    _buildLedgerRow('Gross Order Sales / Earnings', CurrencyFormatter.formatMinor(slip.grossAmountMinor)),
                    if (slip.commissionDeductionMinor > 0)
                      _buildLedgerRow('Less: Platform Commission (15% Net)', '- ${CurrencyFormatter.formatMinor(slip.commissionDeductionMinor)}', color: AppColors.nonVegRed),
                    if (slip.taxDeductionMinor > 0)
                      _buildLedgerRow('Less: TDS / TCS Withholding (1%)', '- ${CurrencyFormatter.formatMinor(slip.taxDeductionMinor)}', color: AppColors.nonVegRed),
                    if (slip.codDeductionMinor > 0)
                      _buildLedgerRow('Less: COD Cash in Hand Reconciled', '- ${CurrencyFormatter.formatMinor(slip.codDeductionMinor)}', color: AppColors.nonVegRed),
                    const Divider(height: 14),
                    _buildLedgerRow('Net Deposited into Bank Account', CurrencyFormatter.formatMinor(slip.netPayableMinor), isBold: true, color: AppColors.vegGreen),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.download, size: 16),
                    label: const Text('DOWNLOAD PDF / CSV', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('📄 Settlement Slip #${slip.settlementId} exported to PDF.')),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('CLOSE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.white)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isHighlighted = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isHighlighted ? FontWeight.w900 : FontWeight.bold,
                color: isHighlighted ? AppColors.primary : AppColors.textPrimary,
                fontFamily: isHighlighted ? 'monospace' : null,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLedgerRow(String label, String value, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: TextStyle(fontSize: 11, fontWeight: isBold ? FontWeight.bold : FontWeight.normal), overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 8),
          Text(value, style: TextStyle(fontSize: 11, fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: color ?? AppColors.textPrimary)),
        ],
      ),
    );
  }
}
