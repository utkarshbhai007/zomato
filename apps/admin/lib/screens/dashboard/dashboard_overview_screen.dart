import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'components/kpi_metric_card.dart';
import 'components/order_status_pipeline.dart';
import 'components/revenue_analytics_chart.dart';

enum AdminDateFilter {
  today,
  yesterday,
  last7Days,
  thisMonth,
}

class DashboardOverviewScreen extends StatefulWidget {
  final VoidCallback? onNavigateToRestaurants;
  final VoidCallback? onNavigateToRiders;
  final VoidCallback? onNavigateToOrders;

  const DashboardOverviewScreen({
    super.key,
    this.onNavigateToRestaurants,
    this.onNavigateToRiders,
    this.onNavigateToOrders,
  });

  @override
  State<DashboardOverviewScreen> createState() => _DashboardOverviewScreenState();
}

class _DashboardOverviewScreenState extends State<DashboardOverviewScreen> {
  AdminDateFilter _dateFilter = AdminDateFilter.today;
  String _selectedCity = 'All Cities (PAN India)';

  final List<String> _cities = [
    'All Cities (PAN India)',
    'Bengaluru (Indiranagar / Koramangala)',
    'Mumbai (Bandra / Andheri)',
    'Delhi NCR (CyberHub / Noida)',
    'Hyderabad (Hitec City / Jubilee Hills)',
  ];

  @override
  Widget build(BuildContext context) {
    // Dynamic values based on date filter
    String gmvText = '₹ 24,85,000';
    String ordersText = '1,420 Orders';
    String commText = '₹ 3,72,750';
    String customersText = '8,420 Users';
    String restaurantsText = '64 Active';
    String ridersText = '142 Active';
    String refundsText = '₹ 8,450 (1.4%)';
    String aovText = '₹ 485.00';

    if (_dateFilter == AdminDateFilter.today) {
      gmvText = '₹ 2,48,500';
      ordersText = '128 Orders';
      commText = '₹ 37,275';
      customersText = '8,420 (+42 New)';
      restaurantsText = '48 Open Now';
      ridersText = '28 On Duty';
      refundsText = '₹ 1,120 (0.8%)';
      aovText = '₹ 512.00';
    } else if (_dateFilter == AdminDateFilter.thisMonth) {
      gmvText = '₹ 98,40,000';
      ordersText = '5,820 Orders';
      commText = '₹ 14,76,000';
      customersText = '12,850 Users';
      restaurantsText = '64 Active';
      ridersText = '142 Active';
      refundsText = '₹ 32,400 (1.2%)';
      aovText = '₹ 490.00';
    }

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Top Filter Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 750;

              final filterChips = Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildDateChip('Today', AdminDateFilter.today),
                  _buildDateChip('Yesterday', AdminDateFilter.yesterday),
                  _buildDateChip('Last 7 Days', AdminDateFilter.last7Days),
                  _buildDateChip('This Month', AdminDateFilter.thisMonth),
                ],
              );

              final cityDropdown = Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCity,
                    icon: const Icon(Icons.keyboard_arrow_down, size: 18),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    items: _cities.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedCity = val);
                    },
                  ),
                ),
              );

              return Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SingleChildScrollView(scrollDirection: Axis.horizontal, child: filterChips),
                  cityDropdown,
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 20),

        // Section 1: 8 Multi-Metric KPI Cards
        LayoutBuilder(
          builder: (context, constraints) {
            final int crossAxisCount = constraints.maxWidth > 1200
                ? 4
                : (constraints.maxWidth > 700 ? 2 : 1);
            final double childAspectRatio = constraints.maxWidth > 1200
                ? 1.5
                : (constraints.maxWidth > 700 ? 1.8 : 2.5);

            return GridView.count(
              crossAxisCount: crossAxisCount,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: childAspectRatio,
              children: [
                KpiMetricCard(
                  title: 'Gross Merchandise Value (GMV)',
                  value: gmvText,
                  subtitle: 'Total customer order volume',
                  icon: Icons.currency_rupee,
                  iconColor: AppColors.primary,
                  trendText: '+18.4%',
                  isPositiveTrend: true,
                ),
                KpiMetricCard(
                  title: 'Platform Revenue (15% Comm)',
                  value: commText,
                  subtitle: 'Net marketplace commission take',
                  icon: Icons.account_balance_wallet,
                  iconColor: AppColors.vegGreen,
                  trendText: '+18.4%',
                  isPositiveTrend: true,
                ),
                KpiMetricCard(
                  title: 'Total Order Volume',
                  value: ordersText,
                  subtitle: 'Completed & in-flight food trips',
                  icon: Icons.receipt_long,
                  iconColor: Colors.blue.shade700,
                  trendText: '+12.5%',
                  isPositiveTrend: true,
                  onTap: widget.onNavigateToOrders,
                ),
                KpiMetricCard(
                  title: 'Total Registered Customers',
                  value: customersText,
                  subtitle: 'Active diners across all zones',
                  icon: Icons.people_alt,
                  iconColor: Colors.teal.shade700,
                  trendText: '+42 Today',
                  isPositiveTrend: true,
                ),
                KpiMetricCard(
                  title: 'Active Restaurant Partners',
                  value: restaurantsText,
                  subtitle: '12 Onboarding KYC pending',
                  icon: Icons.restaurant,
                  iconColor: Colors.orange.shade800,
                  trendText: '+4 New',
                  isPositiveTrend: true,
                  onTap: widget.onNavigateToRestaurants,
                ),
                KpiMetricCard(
                  title: 'Online Fleet Riders',
                  value: ridersText,
                  subtitle: 'Live GPS connected couriers',
                  icon: Icons.two_wheeler,
                  iconColor: Colors.deepPurple.shade600,
                  trendText: '+8 Shift',
                  isPositiveTrend: true,
                  onTap: widget.onNavigateToRiders,
                ),
                KpiMetricCard(
                  title: 'Refunds & Cancellations',
                  value: refundsText,
                  subtitle: 'Healthy low defect rate (< 2%)',
                  icon: Icons.assignment_return,
                  iconColor: AppColors.nonVegRed,
                  trendText: '-0.3%',
                  isPositiveTrend: true, // Lower refunds is positive
                ),
                KpiMetricCard(
                  title: 'Average Order Value (AOV)',
                  value: aovText,
                  subtitle: 'Basket size per delivered meal',
                  icon: Icons.shopping_bag_outlined,
                  iconColor: Colors.indigo.shade700,
                  trendText: '+4.2%',
                  isPositiveTrend: true,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),

        // Section 2: Order Status Pipeline
        const OrderStatusPipeline(),
        const SizedBox(height: 20),

        // Section 3: Revenue & Demand Analytics Charts
        const RevenueAnalyticsChart(),
        const SizedBox(height: 20),

        // Section 4: Recent Settlement & Operations Ledger
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.grey.shade200),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('RECENT SETTLEMENT & DISPATCH AUDIT LOG', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('📄 Exporting Audit Log Statement...')),
                        );
                      },
                      child: const Text('EXPORT CSV', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary)),
                    ),
                  ],
                ),
                const Divider(height: 16),
                _buildLedgerRow(Icons.check_circle, AppColors.vegGreen, 'Restaurant Payout Processed', 'Spice Junction Biryani (#REST_01)', '₹ 24,120.00 • Net of 15% Take-rate', '10 mins ago'),
                const Divider(height: 12),
                _buildLedgerRow(Icons.two_wheeler, AppColors.primary, 'Weekly Rider Payout Settled', 'Rohan Sharma (KA-05-EJ-1234)', '₹ 4,280.00 • 34 Completed Trips', '25 mins ago'),
                const Divider(height: 12),
                _buildLedgerRow(Icons.store, Colors.blue.shade700, 'New Partner Store Approved', 'Tandoori Nights & Grills (#REST_99)', 'FSSAI Verified: 11223344556677', '1 hour ago'),
                const Divider(height: 12),
                _buildLedgerRow(Icons.support_agent, Colors.orange.shade800, 'Customer Ticket Resolved', 'Refund Approved for Spilled Beverage (#ORD_4891)', '₹ 85.00 Credited to PriBite Wallet', '2 hours ago'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateChip(String label, AdminDateFilter filter) {
    final isSel = _dateFilter == filter;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isSel ? Colors.white : AppColors.textPrimary)),
        selected: isSel,
        selectedColor: AppColors.primary,
        onSelected: (sel) {
          if (sel) setState(() => _dateFilter = filter);
        },
      ),
    );
  }

  Widget _buildLedgerRow(IconData icon, Color iconColor, String title, String subtitle, String amount, String time) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: iconColor.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(amount, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
              Text(time, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}
