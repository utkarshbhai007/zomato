import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';

enum ReportDateFilter {
  today,
  yesterday,
  last7Days,
  thisMonth,
}

class RestaurantReportsScreen extends StatefulWidget {
  final String restaurantId;
  final List<OrderModel> orders;

  const RestaurantReportsScreen({
    super.key,
    this.restaurantId = 'rest_1',
    required this.orders,
  });

  @override
  State<RestaurantReportsScreen> createState() => _RestaurantReportsScreenState();
}

class _RestaurantReportsScreenState extends State<RestaurantReportsScreen> {
  ReportDateFilter _selectedFilter = ReportDateFilter.last7Days;

  List<OrderModel> _getFilteredOrders() {
    final now = DateTime.now();
    switch (_selectedFilter) {
      case ReportDateFilter.today:
        return widget.orders.where((o) => o.createdAt.year == now.year && o.createdAt.month == now.month && o.createdAt.day == now.day).toList();
      case ReportDateFilter.yesterday:
        final yesterday = now.subtract(const Duration(days: 1));
        return widget.orders.where((o) => o.createdAt.year == yesterday.year && o.createdAt.month == yesterday.month && o.createdAt.day == yesterday.day).toList();
      case ReportDateFilter.last7Days:
        final sevenDaysAgo = now.subtract(const Duration(days: 7));
        return widget.orders.where((o) => o.createdAt.isAfter(sevenDaysAgo)).toList();
      case ReportDateFilter.thisMonth:
        return widget.orders.where((o) => o.createdAt.year == now.year && o.createdAt.month == now.month).toList();
    }
  }

  void _exportReport(String format) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Export $format Report'),
        content: Text('Generating official financial settlement and sales report for ${_getFilterLabel(_selectedFilter)} in $format format...'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('✅ $format Report downloaded successfully.')),
              );
            },
            child: const Text('DOWNLOAD', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  String _getFilterLabel(ReportDateFilter filter) {
    switch (filter) {
      case ReportDateFilter.today:
        return 'Today';
      case ReportDateFilter.yesterday:
        return 'Yesterday';
      case ReportDateFilter.last7Days:
        return 'Last 7 Days';
      case ReportDateFilter.thisMonth:
        return 'This Month (MTD)';
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentOrders = _getFilteredOrders();
    final deliveredOrders = currentOrders.where((o) => o.status == OrderStatus.delivered).toList();
    final cancelledOrders = currentOrders.where((o) => o.status == OrderStatus.cancelled).toList();

    // Financial calculations
    final int grossSalesMinor = currentOrders.where((o) => o.status != OrderStatus.cancelled).fold(0, (sum, o) => sum + o.grandTotalMinor);
    final int totalDiscountsMinor = currentOrders.fold(0, (sum, o) => sum + o.discountMinor);
    final int commissionMinor = (grossSalesMinor * 0.15).toInt();
    final int gstOnCommissionMinor = (commissionMinor * 0.18).toInt();
    final int netPayableMinor = grossSalesMinor - commissionMinor - gstOnCommissionMinor;

    final int totalOrdersCount = currentOrders.length;
    final double cancellationRate = totalOrdersCount > 0 ? (cancelledOrders.length / totalOrdersCount * 100) : 0.0;

    // Top selling items aggregation
    final Map<String, int> itemCounts = {};
    final Map<String, int> itemRevenue = {};
    for (final ord in deliveredOrders) {
      for (final it in ord.items) {
        itemCounts[it.item.name] = (itemCounts[it.item.name] ?? 0) + it.quantity;
        itemRevenue[it.item.name] = (itemRevenue[it.item.name] ?? 0) + it.itemTotalMinor;
      }
    }
    final topItems = itemCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header with Export Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('FINANCIAL & SALES REPORTS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textSecondary)),
              PopupMenuButton<String>(
                icon: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.download, size: 14, color: Colors.white),
                      SizedBox(width: 4),
                      Text('EXPORT', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                onSelected: _exportReport,
                itemBuilder: (ctx) => [
                  const PopupMenuItem(value: 'PDF', child: Text('📄 Export as PDF Statement')),
                  const PopupMenuItem(value: 'CSV', child: Text('📊 Export as Excel / CSV')),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Date Range Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ReportDateFilter.values.map((f) {
                final isSel = _selectedFilter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(_getFilterLabel(f), style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isSel ? Colors.white : AppColors.textPrimary)),
                    selected: isSel,
                    selectedColor: AppColors.primary,
                    onSelected: (sel) {
                      if (sel) setState(() => _selectedFilter = f);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // 1. Financial Performance Summary Cards
          Row(
            children: [
              Expanded(child: _buildKpiCard('Gross Sales', CurrencyFormatter.formatMinor(grossSalesMinor), AppColors.primary)),
              const SizedBox(width: 10),
              Expanded(child: _buildKpiCard('Net Payable', CurrencyFormatter.formatMinor(netPayableMinor), AppColors.vegGreen)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _buildKpiCard('Total Orders', '$totalOrdersCount orders', Colors.teal)),
              const SizedBox(width: 10),
              Expanded(child: _buildKpiCard('Discounts Given', CurrencyFormatter.formatMinor(totalDiscountsMinor), Colors.orange)),
            ],
          ),
          const SizedBox(height: 16),

          // 2. Settlement Breakdown Table Card
          const Text('SETTLEMENT BREAKDOWN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildReportRow('Gross Revenue (Delivered Orders)', CurrencyFormatter.formatMinor(grossSalesMinor)),
                  const Divider(height: 16),
                  _buildReportRow('Total Customer Discounts', '- ${CurrencyFormatter.formatMinor(totalDiscountsMinor)}', isRed: true),
                  const Divider(height: 16),
                  _buildReportRow('Platform Commission (15%)', '- ${CurrencyFormatter.formatMinor(commissionMinor)}', isRed: true),
                  const Divider(height: 16),
                  _buildReportRow('GST on Commission (18%)', '- ${CurrencyFormatter.formatMinor(gstOnCommissionMinor)}', isRed: true),
                  const Divider(height: 16),
                  _buildReportRow('Net Payout Receivable', CurrencyFormatter.formatMinor(netPayableMinor), isBold: true),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // 3. Cancellation & Refund Summary
          const Text('CANCELLATION & REFUND METRICS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Cancelled Orders:', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                          Text('${cancelledOrders.length} orders (${cancellationRate.toStringAsFixed(1)}%)',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: cancelledOrders.isEmpty ? AppColors.vegGreen : AppColors.nonVegRed)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: (cancellationRate < 3.0 ? AppColors.vegGreen : AppColors.nonVegRed).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          cancellationRate < 3.0 ? 'HEALTHY RATE' : 'ACTION REQUIRED',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: cancellationRate < 3.0 ? AppColors.vegGreen : AppColors.nonVegRed),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 16),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Primary Cancellation Causes:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.textSecondary)),
                  ),
                  const SizedBox(height: 6),
                  _buildCauseRow('Item Out of Stock', '50%'),
                  _buildCauseRow('Kitchen Overload / Rush', '30%'),
                  _buildCauseRow('Customer Cancellation (<60s)', '20%'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // 4. Top-Selling Items Leaderboard
          const Text('TOP-SELLING DISHES LEADERBOARD', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          if (topItems.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Center(child: Text('No item sales recorded for this period.', style: TextStyle(fontSize: 12, color: Colors.grey.shade600))),
              ),
            )
          else
            ...topItems.take(5).map((entry) {
              final revenue = itemRevenue[entry.key] ?? 0;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primaryLight,
                    child: Text('#${topItems.indexOf(entry) + 1}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 12)),
                  ),
                  title: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  subtitle: Text('${entry.value} portions sold', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  trailing: Text(
                    CurrencyFormatter.formatMinor(revenue),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary),
                  ),
                ),
              );
            }),
          const SizedBox(height: 20),

          // 5. Customer Ratings & Reviews Breakdown
          const Text('CUSTOMER RATINGS & QUALITY SUMMARY', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.vegGreen,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          children: [
                            Text('4.6', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
                            SizedBox(width: 4),
                            Icon(Icons.star, color: Colors.white, size: 20),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Overall Restaurant Rating', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            Text('Based on 420 customer ratings this month', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  _buildQualityRatingRow('Food Taste & Freshness', 4.8),
                  const SizedBox(height: 6),
                  _buildQualityRatingRow('Packaging & Spill-Proofing', 4.6),
                  const SizedBox(height: 6),
                  _buildQualityRatingRow('Kitchen Handover Speed', 4.7),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildCauseRow(String label, String pct) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('• $label', style: const TextStyle(fontSize: 11)),
          Text(pct, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildQualityRatingRow(String label, double rating) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12)),
        Row(
          children: [
            Text('$rating', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            const Icon(Icons.star, color: Colors.amber, size: 14),
          ],
        ),
      ],
    );
  }

  Widget _buildReportRow(String label, String value, {bool isRed = false, bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontSize: 12)),
        Text(
          value,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isRed ? AppColors.nonVegRed : (isBold ? AppColors.primary : AppColors.textPrimary),
            fontSize: isBold ? 15 : 12,
          ),
        ),
      ],
    );
  }

  Widget _buildKpiCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
