import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';

class PayoutSettlementSlipDialog extends StatelessWidget {
  final RiderModel? rider;
  final String settlementId;
  final String dateRange;
  final int grossEarningsMinor;
  final int incentivesMinor;
  final int tipsMinor;
  final int codCollectedMinor;
  final int adjustmentsMinor;
  final int netSettledMinor;
  final String status; // 'PAID' or 'PENDING'
  final String? utrNumber;
  final DateTime transferDate;

  const PayoutSettlementSlipDialog({
    super.key,
    this.rider,
    this.settlementId = 'STL_2026_W34_8912',
    this.dateRange = 'Aug 18, 2026 - Aug 24, 2026',
    this.grossEarningsMinor = 840000, // ₹8,400.00
    this.incentivesMinor = 180000,    // ₹1,800.00
    this.tipsMinor = 45000,          // ₹450.00
    this.codCollectedMinor = 320000,  // ₹3,200.00
    this.adjustmentsMinor = 0,
    this.netSettledMinor = 745000,    // ₹7,450.00
    this.status = 'PAID',
    this.utrNumber = 'HDFCR5202608240098124',
    required this.transferDate,
  });

  static void show(
    BuildContext context, {
    RiderModel? rider,
    String? settlementId,
    String? dateRange,
    int? grossEarningsMinor,
    int? incentivesMinor,
    int? tipsMinor,
    int? codCollectedMinor,
    int? adjustmentsMinor,
    int? netSettledMinor,
    String? status,
    String? utrNumber,
    DateTime? transferDate,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => PayoutSettlementSlipDialog(
        rider: rider,
        settlementId: settlementId ?? 'STL_2026_W34_8912',
        dateRange: dateRange ?? 'Aug 18, 2026 - Aug 24, 2026',
        grossEarningsMinor: grossEarningsMinor ?? 840000,
        incentivesMinor: incentivesMinor ?? 180000,
        tipsMinor: tipsMinor ?? 45000,
        codCollectedMinor: codCollectedMinor ?? 320000,
        adjustmentsMinor: adjustmentsMinor ?? 0,
        netSettledMinor: netSettledMinor ?? 745000,
        status: status ?? 'PAID',
        utrNumber: utrNumber ?? 'HDFCR5202608240098124',
        transferDate: transferDate ?? DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isPaid = status == 'PAID';

    return Material(
      color: Colors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Bank Settlement Statement', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(settlementId, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontFamily: 'monospace')),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isPaid ? AppColors.vegGreen.withOpacity(0.1) : Colors.amber.shade100,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    isPaid ? 'PAID TO BANK ✅' : 'PROCESSING PENDING ⏳',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isPaid ? AppColors.vegGreen : Colors.amber.shade900),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),

            // Cycle & Net Transfer Amount
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Settlement Cycle:', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      Text(dateRange, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('NET SETTLED AMOUNT:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      Text(
                        CurrencyFormatter.formatMinor(netSettledMinor),
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Itemized Calculation Breakdown
            const Text('SETTLEMENT BREAKDOWN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            _buildRow('Base Order Deliveries (35 Trips)', CurrencyFormatter.formatMinor(grossEarningsMinor)),
            _buildRow('Peak Surge & Target Incentives', '+ ${CurrencyFormatter.formatMinor(incentivesMinor)}', color: AppColors.vegGreen),
            _buildRow('Customer Tips (100% Pass-Through)', '+ ${CurrencyFormatter.formatMinor(tipsMinor)}', color: AppColors.vegGreen),
            _buildRow('COD Cash Reconciled (Handed/Held)', '- ${CurrencyFormatter.formatMinor(codCollectedMinor)}', color: AppColors.nonVegRed),
            if (adjustmentsMinor != 0)
              _buildRow('Platform Adjustments / Fuel Credit', '${adjustmentsMinor > 0 ? "+" : "-"} ${CurrencyFormatter.formatMinor(adjustmentsMinor.abs())}'),
            const Divider(height: 16),
            _buildRow('Total Net Bank Payout', CurrencyFormatter.formatMinor(netSettledMinor), isBold: true),
            const SizedBox(height: 16),

            // Beneficiary Bank Details
            const Text('BANK TRANSFER DETAILS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  _buildBankRow('Bank Name', rider?.bankName ?? 'HDFC Bank Ltd'),
                  _buildBankRow('Account Number', rider?.bankAccountNumber != null ? '******${rider!.bankAccountNumber!.substring(rider!.bankAccountNumber!.length > 4 ? rider!.bankAccountNumber!.length - 4 : 0)}' : '******5019'),
                  _buildBankRow('IFSC Code', rider?.bankIfscCode ?? 'HDFC0001234'),
                  if (utrNumber != null)
                    _buildBankRow('Bank UTR Ref No.', utrNumber!, isMonospace: true),
                  _buildBankRow('Transfer Time', '${transferDate.day}/${transferDate.month}/${transferDate.year} 06:30 AM'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Export Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.download, size: 16),
                    label: const Text('PDF SLIP', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('📄 Downloading official PDF Settlement Slip...')),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.table_chart, size: 16),
                    label: const Text('CSV REPORT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('📊 Exporting CSV Statement...')),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(
            value,
            style: TextStyle(fontSize: 12, fontWeight: isBold ? FontWeight.bold : FontWeight.w600, color: color ?? (isBold ? AppColors.primary : AppColors.textPrimary)),
          ),
        ],
      ),
    );
  }

  Widget _buildBankRow(String label, String value, {bool isMonospace = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          Text(
            value,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, fontFamily: isMonospace ? 'monospace' : null),
          ),
        ],
      ),
    );
  }
}
