import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:ui/ui.dart';

class RevenueAnalyticsChart extends StatelessWidget {
  const RevenueAnalyticsChart({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> dailyRevenue = [
      {'day': 'Mon', 'sales': 320000, 'comm': 48000, 'ratio': 0.43},
      {'day': 'Tue', 'sales': 380000, 'comm': 57000, 'ratio': 0.51},
      {'day': 'Wed', 'sales': 340000, 'comm': 51000, 'ratio': 0.46},
      {'day': 'Thu', 'sales': 410000, 'comm': 61500, 'ratio': 0.55},
      {'day': 'Fri', 'sales': 520000, 'comm': 78000, 'ratio': 0.70},
      {'day': 'Sat', 'sales': 680000, 'comm': 102000, 'ratio': 0.92},
      {'day': 'Sun', 'sales': 740000, 'comm': 111000, 'ratio': 1.00},
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 800;

        if (isCompact) {
          return Column(
            children: [
              _buildRevenueCard(dailyRevenue),
              const SizedBox(height: 16),
              _buildDemandCard(),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 3, child: _buildRevenueCard(dailyRevenue)),
            const SizedBox(width: 16),
            Expanded(flex: 2, child: _buildDemandCard()),
          ],
        );
      },
    );
  }

  Widget _buildRevenueCard(List<Map<String, dynamic>> dailyRevenue) {
    return Card(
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
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('7-DAY REVENUE & COMMISSION TREND', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    SizedBox(height: 2),
                    Text('Gross Sales (GMV) vs Platform 15% Take-Rate', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                  ],
                ),
                Row(
                  children: [
                    _buildLegendItem('GMV Sales', AppColors.primary),
                    const SizedBox(width: 10),
                    _buildLegendItem('Commission', AppColors.vegGreen),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Bar chart visualizer
            SizedBox(
              height: 160,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: dailyRevenue.map((d) {
                  final double ratio = d['ratio'] as double;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text('₹${((d['sales'] as int) / 100000).toStringAsFixed(1)}L', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                          const SizedBox(height: 4),
                          // Sales Bar
                          Container(
                            height: 110 * ratio,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.85),
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(d['day'] as String, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDemandCard() {
    return Card(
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
            const Text('HOURLY DEMAND DISTRIBUTION', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 2),
            const Text('Peak delivery volume time slots', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
            const SizedBox(height: 14),

            _buildDemandRow('Dinner Peak (07 PM - 11 PM)', 0.40, '40% of Daily Volume', AppColors.primary),
            const SizedBox(height: 8),
            _buildDemandRow('Lunch Rush (12 PM - 03 PM)', 0.34, '34% of Daily Volume', Colors.orange.shade700),
            const SizedBox(height: 8),
            _buildDemandRow('Evening Snacks (04 PM - 06 PM)', 0.14, '14% of Daily Volume', Colors.blue.shade700),
            const SizedBox(height: 8),
            _buildDemandRow('Breakfast (08 AM - 11 AM)', 0.12, '12% of Daily Volume', AppColors.vegGreen),
          ],
        ),
      ),
    );
  }

  Widget _buildDemandRow(String label, double ratio, String percentage, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
            const SizedBox(width: 8),
            Text(percentage, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 6,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
      ],
    );
  }
}
