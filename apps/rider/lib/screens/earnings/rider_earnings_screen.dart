import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'payout_settlement_slip_dialog.dart';

enum EarningsDateFilter {
  today,
  yesterday,
  thisWeek,
  lastWeek,
  thisMonth,
}

class RiderEarningsScreen extends StatefulWidget {
  final RiderModel? rider;
  final List<OrderModel> completedOrders;

  const RiderEarningsScreen({
    super.key,
    this.rider,
    this.completedOrders = const [],
  });

  @override
  State<RiderEarningsScreen> createState() => _RiderEarningsScreenState();
}

class _RiderEarningsScreenState extends State<RiderEarningsScreen> {
  EarningsDateFilter _selectedFilter = EarningsDateFilter.today;

  int _getCompletedCount() {
    final liveCount = widget.completedOrders.where((o) => o.status == OrderStatus.delivered).length;
    switch (_selectedFilter) {
      case EarningsDateFilter.today:
        return liveCount > 0 ? liveCount : 6;
      case EarningsDateFilter.yesterday:
        return 8;
      case EarningsDateFilter.thisWeek:
        return 34;
      case EarningsDateFilter.lastWeek:
        return 42;
      case EarningsDateFilter.thisMonth:
        return 148;
    }
  }

  @override
  Widget build(BuildContext context) {
    final int completedTrips = _getCompletedCount();
    final int basePayMinor = completedTrips * 2500; // ₹25 base per trip
    final int distancePayMinor = completedTrips * 1200; // ₹12 distance per trip
    final int surgeIncentivesMinor = completedTrips * 800; // ₹8 surge per trip
    final int tipsMinor = completedTrips * 300; // ₹3 tips avg
    final int targetBonusMinor = completedTrips >= 6 ? 15000 : 0; // ₹150 bonus if >=6 trips
    final int grossEarningsMinor = basePayMinor + distancePayMinor + surgeIncentivesMinor + tipsMinor + targetBonusMinor;
    final int codCollectedMinor = (completedTrips * 0.4 * 45000).round(); // ~40% COD orders @ ₹450 avg

    final int pendingPayoutMinor = grossEarningsMinor > codCollectedMinor ? (grossEarningsMinor - codCollectedMinor) : 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Section 1: Date Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('Today', EarningsDateFilter.today),
                _buildFilterChip('Yesterday', EarningsDateFilter.yesterday),
                _buildFilterChip('This Week', EarningsDateFilter.thisWeek),
                _buildFilterChip('Last Week', EarningsDateFilter.lastWeek),
                _buildFilterChip('This Month', EarningsDateFilter.thisMonth),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Section 2: Main Net Payout Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primary.withOpacity(0.85)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('TOTAL RIDER EARNINGS', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                    Icon(Icons.account_balance_wallet, color: Colors.white, size: 20),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  CurrencyFormatter.formatMinor(grossEarningsMinor),
                  style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('$completedTrips Trips Delivered', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                      Text('Avg ${CurrencyFormatter.formatMinor((grossEarningsMinor / (completedTrips > 0 ? completedTrips : 1)).round())} / trip', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Section 3: Daily Target Milestone Progress Card
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('DAILY SHIFT INCENTIVE TARGET 🎯', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.textSecondary)),
                      Text(completedTrips >= 8 ? 'ACHIEVED! +₹150' : '${8 - (completedTrips > 8 ? 8 : completedTrips)} more trips for ₹150', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.vegGreen)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (completedTrips / 8.0).clamp(0.0, 1.0),
                      minHeight: 6,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.vegGreen),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text('Complete 8 orders during peak hours to unlock ₹150 direct wallet bonus.', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Section 4: Financial Metrics Grid
          const Text('EARNINGS BREAKDOWN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildMetricCard('Base Delivery Pay', CurrencyFormatter.formatMinor(basePayMinor), Icons.two_wheeler, AppColors.primary)),
              const SizedBox(width: 10),
              Expanded(child: _buildMetricCard('Distance Payout', CurrencyFormatter.formatMinor(distancePayMinor), Icons.route, Colors.blue.shade700)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _buildMetricCard('Surge & Bonus', CurrencyFormatter.formatMinor(surgeIncentivesMinor + targetBonusMinor), Icons.bolt, Colors.orange.shade800)),
              const SizedBox(width: 10),
              Expanded(child: _buildMetricCard('Customer Tips (100%)', CurrencyFormatter.formatMinor(tipsMinor), Icons.volunteer_activism, AppColors.vegGreen)),
            ],
          ),
          const SizedBox(height: 16),

          // Section 5: COD Reconciliation & Pending Payout
          const Text('SETTLEMENT & COD RECONCILIATION', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('COD Cash Handled (In Hand)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          Text('To be adjusted against bank payout', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                        ],
                      ),
                      Text(CurrencyFormatter.formatMinor(codCollectedMinor), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.nonVegRed)),
                    ],
                  ),
                  const Divider(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Pending Net Transfer', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          Text('Next cycle payout to bank account', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                        ],
                      ),
                      Text(CurrencyFormatter.formatMinor(pendingPayoutMinor), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.primary)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.receipt_long, size: 16),
                      label: const Text('VIEW LATEST BANK SETTLEMENT SLIP ➔', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      onPressed: () {
                        PayoutSettlementSlipDialog.show(
                          context,
                          rider: widget.rider,
                          grossEarningsMinor: grossEarningsMinor,
                          incentivesMinor: surgeIncentivesMinor + targetBonusMinor,
                          tipsMinor: tipsMinor,
                          codCollectedMinor: codCollectedMinor,
                          netSettledMinor: pendingPayoutMinor > 0 ? pendingPayoutMinor : 745000,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Section 6: Order-by-Order History Breakdown
          const Text('RECENT COMPLETED TRIPS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          _buildTripHistoryTile('ORD_4891', 'Spice Junction Biryani', '4.2 km', 4800, '02:45 PM', isCod: false),
          _buildTripHistoryTile('ORD_4882', 'Punjab Grill Curries', '3.1 km', 4200, '01:15 PM', isCod: true, codAmount: 56000),
          _buildTripHistoryTile('ORD_4876', 'Burger King Express', '2.4 km', 3600, '12:20 PM', isCod: false),
          _buildTripHistoryTile('ORD_4860', 'Chai Point HAL Stage', '1.8 km', 3200, '11:05 AM', isCod: false),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, EarningsDateFilter filter) {
    final isSel = _selectedFilter == filter;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isSel ? Colors.white : AppColors.textPrimary)),
        selected: isSel,
        selectedColor: AppColors.primary,
        onSelected: (sel) {
          if (sel) setState(() => _selectedFilter = filter);
        },
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(child: Text(title, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
            ],
          ),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildTripHistoryTile(String orderId, String restaurant, String distance, int earningMinor, String time, {bool isCod = false, int? codAmount}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.delivery_dining, color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(restaurant, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    Text('#$orderId • $distance • $time', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                    if (isCod && codAmount != null)
                      Text('💵 COD Collected: ${CurrencyFormatter.formatMinor(codAmount)}', style: const TextStyle(fontSize: 10, color: AppColors.nonVegRed, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
            Text(
              CurrencyFormatter.formatMinor(earningMinor),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.vegGreen),
            ),
          ],
        ),
      ),
    );
  }
}
