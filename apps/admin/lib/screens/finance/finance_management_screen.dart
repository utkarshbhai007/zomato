import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'settlement_slip_modal.dart';

class GatewayTransactionModel {
  final String paymentId;
  final String orderId;
  final String customerName;
  final String method; // 'UPI (Google Pay)', 'Credit Card (Visa)', 'Netbanking'
  final int amountMinor;
  final String status; // 'SUCCESS', 'FAILED', 'REFUNDED'
  final DateTime timestamp;

  const GatewayTransactionModel({
    required this.paymentId,
    required this.orderId,
    required this.customerName,
    required this.method,
    required this.amountMinor,
    required this.status,
    required this.timestamp,
  });
}

class FinanceManagementScreen extends StatefulWidget {
  const FinanceManagementScreen({super.key});

  @override
  State<FinanceManagementScreen> createState() => _FinanceManagementScreenState();
}

class _FinanceManagementScreenState extends State<FinanceManagementScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedDate = 'This Month';
  String _searchQuery = '';

  final List<GatewayTransactionModel> _gatewayTransactions = [
    GatewayTransactionModel(
      paymentId: 'pay_Kj98124Hdk2',
      orderId: 'ORD_4891',
      customerName: 'Utkarsh Anand',
      method: 'UPI (Google Pay)',
      amountMinor: 71200,
      status: 'SUCCESS',
      timestamp: DateTime.now().subtract(const Duration(minutes: 35)),
    ),
    GatewayTransactionModel(
      paymentId: 'pay_Nm77123Lks9',
      orderId: 'ORD_4820',
      customerName: 'Priya Sharma',
      method: 'Credit Card (HDFC Visa)',
      amountMinor: 48500,
      status: 'SUCCESS',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    GatewayTransactionModel(
      paymentId: 'pay_Ff12903Zaa1',
      orderId: 'ORD_4512',
      customerName: 'Rahul Deshmukh',
      method: 'UPI (PhonePe)',
      amountMinor: 24500,
      status: 'REFUNDED',
      timestamp: DateTime.now().subtract(const Duration(hours: 6)),
    ),
    GatewayTransactionModel(
      paymentId: 'pay_Xx88910Qwe4',
      orderId: 'ORD_4401',
      customerName: 'Karan Mehra',
      method: 'Netbanking (ICICI)',
      amountMinor: 32000,
      status: 'FAILED',
      timestamp: DateTime.now().subtract(const Duration(hours: 12)),
    ),
  ];

  final List<SettlementSlipModel> _restaurantSettlements = [
    SettlementSlipModel(
      settlementId: 'SETT_REST_01',
      beneficiaryName: 'Spice Junction Biryani',
      beneficiaryType: 'Restaurant Partner',
      beneficiaryId: 'rest_01',
      bankName: 'HDFC Bank, Indiranagar Branch',
      accountNumber: '•••••••• 1234',
      ifscCode: 'HDFC0001234',
      utrNumber: 'HDFCR5202608240098124',
      grossAmountMinor: 92400000, // ₹9,24,000.00
      commissionDeductionMinor: 13860000, // ₹1,38,600.00 (15%)
      taxDeductionMinor: 924000, // ₹9,240.00 (1% TDS)
      netPayableMinor: 77616000, // ₹7,76,160.00
      processedAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    SettlementSlipModel(
      settlementId: 'SETT_REST_02',
      beneficiaryName: 'Punjab Grill & Curry House',
      beneficiaryType: 'Restaurant Partner',
      beneficiaryId: 'rest_02',
      bankName: 'ICICI Bank, Koramangala Branch',
      accountNumber: '•••••••• 5678',
      ifscCode: 'ICIC0000567',
      utrNumber: 'ICICR5202608240044199',
      grossAmountMinor: 64200000, // ₹6,42,000.00
      commissionDeductionMinor: 8988000, // ₹89,880.00 (14%)
      taxDeductionMinor: 642000, // ₹6,420.00
      netPayableMinor: 54570000, // ₹5,45,700.00
      processedAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];

  final List<SettlementSlipModel> _riderSettlements = [
    SettlementSlipModel(
      settlementId: 'SETT_RIDER_01',
      beneficiaryName: 'Rohan Sharma',
      beneficiaryType: 'Courier Partner',
      beneficiaryId: 'rider_01',
      bankName: 'State Bank of India (Indiranagar)',
      accountNumber: '•••••••• 9876',
      ifscCode: 'SBIN0001234',
      utrNumber: 'SBINR5202608240078122',
      grossAmountMinor: 2845000, // ₹28,450.00
      codDeductionMinor: 124000, // ₹1,240.00 COD collected
      netPayableMinor: 2721000, // ₹27,210.00
      processedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    SettlementSlipModel(
      settlementId: 'SETT_RIDER_02',
      beneficiaryName: 'Alex Thompson',
      beneficiaryType: 'Courier Partner',
      beneficiaryId: 'rider_02',
      bankName: 'HDFC Bank (Koramangala)',
      accountNumber: '•••••••• 4321',
      ifscCode: 'HDFC0004321',
      utrNumber: 'HDFCR5202608240099411',
      grossAmountMinor: 2210000, // ₹22,100.00
      codDeductionMinor: 85000, // ₹850.00
      netPayableMinor: 2125000, // ₹21,250.00
      processedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Header Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('FINANCE, SETTLEMENTS & COD RECONCILIATION', style: AppTypography.displayLarge),
                  SizedBox(height: 2),
                  Text('Audited payment gateway ledgers, merchant disbursements, and courier cash balancing', style: TextStyle(fontSize: 11, color: AppColors.textSecondary), overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.download, size: 16, color: Colors.white),
              label: const Text('EXPORT CSV STATEMENT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('📄 Financial Statement for $_selectedDate exported to CSV.')),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Executive Financial Metric Pill
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              Expanded(child: _buildMetricItem('Gross Processed GMV', '₹ 24,85,000.00', AppColors.primary)),
              Expanded(child: _buildMetricItem('Platform Take (15%)', '₹ 3,72,750.00', AppColors.vegGreen)),
              Expanded(child: _buildMetricItem('Vendor Settlements', '₹ 18,65,400.00', Colors.blue.shade700)),
              Expanded(child: _buildMetricItem('Rider Disbursements', '₹ 2,46,850.00', Colors.indigo.shade700)),
              Expanded(child: _buildMetricItem('COD Cash Reconciled', '₹ 48,200.00', Colors.amber.shade900)),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Toolbar: Search & Date Filter
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search by Razorpay Payment ID, Order ID, UTR Number, or Beneficiary...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                    ),
                    onChanged: (val) => setState(() => _searchQuery = val),
                  ),
                ),
                const SizedBox(width: 16),
                DropdownButton<String>(
                  value: _selectedDate,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  items: ['Today', 'Yesterday', 'Last 7 Days', 'This Month', 'All Time']
                      .map((d) => DropdownMenuItem(value: d, child: Text('Period: $d')))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedDate = val);
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 4 Tabbed Ledgers
        TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Gateway Transactions (Razorpay)'),
            Tab(text: 'Platform Commission Ledger'),
            Tab(text: 'Restaurant Settlements'),
            Tab(text: 'Rider Payouts & COD'),
          ],
        ),
        const SizedBox(height: 16),

        // Tab Views
        SizedBox(
          height: 600,
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildGatewayTab(),
              _buildCommissionTab(),
              _buildRestaurantSettlementsTab(),
              _buildRiderSettlementsTab(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGatewayTab() {
    return ListView(
      children: _gatewayTransactions.map((tx) {
        Color statusColor = AppColors.vegGreen;
        if (tx.status == 'FAILED') statusColor = AppColors.nonVegRed;
        if (tx.status == 'REFUNDED') statusColor = Colors.orange.shade800;

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: statusColor.withOpacity(0.1), shape: BoxShape.circle),
                  child: Icon(Icons.payment, color: statusColor, size: 18),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(tx.paymentId, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, fontFamily: 'monospace')),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                            child: Text(tx.status, style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: statusColor)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text('Order #${tx.orderId} • Customer: ${tx.customerName} • ${tx.method}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                Text(CurrencyFormatter.formatMinor(tx.amountMinor), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCommissionTab() {
    return ListView(
      children: const [
        _CommissionTile(orderId: 'ORD_4891', storeName: 'Spice Junction Biryani', gmv: '₹ 712.00', rate: '15.0%', take: '₹ 106.80'),
        _CommissionTile(orderId: 'ORD_4820', storeName: 'Punjab Grill & Curry House', gmv: '₹ 485.00', rate: '14.0%', take: '₹ 67.90'),
        _CommissionTile(orderId: 'ORD_4710', storeName: 'The Burger Hub & Shakes', gmv: '₹ 390.00', rate: '16.0%', take: '₹ 62.40'),
        _CommissionTile(orderId: 'ORD_4602', storeName: 'Spice Junction Biryani', gmv: '₹ 340.00', rate: '15.0%', take: '₹ 51.00'),
      ],
    );
  }

  Widget _buildRestaurantSettlementsTab() {
    return ListView(
      children: _restaurantSettlements.map((slip) {
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.store, color: AppColors.primary, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(slip.beneficiaryName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 2),
                      Text('Gross: ${CurrencyFormatter.formatMinor(slip.grossAmountMinor)} • Comm: -${CurrencyFormatter.formatMinor(slip.commissionDeductionMinor)} • TDS: -${CurrencyFormatter.formatMinor(slip.taxDeductionMinor)}', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      Text('UTR: ${slip.utrNumber}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, fontFamily: 'monospace', color: Colors.blueGrey)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(CurrencyFormatter.formatMinor(slip.netPayableMinor), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.vegGreen)),
                    const SizedBox(height: 4),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), visualDensity: VisualDensity.compact),
                      onPressed: () => SettlementSlipModal.show(context, slip: slip),
                      child: const Text('VIEW ADVICE SLIP', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRiderSettlementsTab() {
    return ListView(
      children: _riderSettlements.map((slip) {
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.two_wheeler, color: AppColors.primary, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(slip.beneficiaryName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 2),
                      Text('Earnings: ${CurrencyFormatter.formatMinor(slip.grossAmountMinor)} • COD Deducted: -${CurrencyFormatter.formatMinor(slip.codDeductionMinor)}', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      Text('UTR: ${slip.utrNumber}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, fontFamily: 'monospace', color: Colors.blueGrey)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(CurrencyFormatter.formatMinor(slip.netPayableMinor), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.vegGreen)),
                    const SizedBox(height: 4),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), visualDensity: VisualDensity.compact),
                      onPressed: () => SettlementSlipModal.show(context, slip: slip),
                      child: const Text('VIEW ADVICE SLIP', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMetricItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _CommissionTile extends StatelessWidget {
  final String orderId;
  final String storeName;
  final String gmv;
  final String rate;
  final String take;

  const _CommissionTile({
    required this.orderId,
    required this.storeName,
    required this.gmv,
    required this.rate,
    required this.take,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        leading: const Icon(Icons.monetization_on, color: AppColors.vegGreen),
        title: Text('#$orderId • $storeName', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        subtitle: Text('Gross Order: $gmv • Take-Rate: $rate', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        trailing: Text(take, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.vegGreen)),
      ),
    );
  }
}
