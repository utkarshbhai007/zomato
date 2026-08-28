import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';

class OrderStatusPipeline extends StatelessWidget {
  final int placedCount;
  final int preparingCount;
  final int readyCount;
  final int onTheWayCount;
  final int deliveredCount;
  final int cancelledCount;
  final Function(String status)? onStageTap;

  const OrderStatusPipeline({
    super.key,
    this.placedCount = 12,
    this.preparingCount = 18,
    this.readyCount = 14,
    this.onTheWayCount = 24,
    this.deliveredCount = 56,
    this.cancelledCount = 4,
    this.onStageTap,
  });

  @override
  Widget build(BuildContext context) {
    final totalActive = placedCount + preparingCount + readyCount + onTheWayCount;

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
                Row(
                  children: [
                    const Icon(Icons.alt_route, color: AppColors.primary, size: 20),
                    const SizedBox(width: 8),
                    const Text('LIVE ORDER FULFILLMENT PIPELINE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$totalActive Active Live Orders',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Responsive pipeline stage cards
            LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxWidth < 700;
                if (isCompact) {
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildStageChip('Placed', placedCount, Colors.amber.shade700, Icons.schedule),
                      _buildStageChip('Preparing', preparingCount, Colors.orange.shade700, Icons.soup_kitchen),
                      _buildStageChip('Ready', readyCount, Colors.blue.shade700, Icons.inventory_2),
                      _buildStageChip('On The Way', onTheWayCount, Colors.purple.shade700, Icons.delivery_dining),
                      _buildStageChip('Delivered', deliveredCount, AppColors.vegGreen, Icons.check_circle),
                      _buildStageChip('Cancelled', cancelledCount, AppColors.nonVegRed, Icons.cancel),
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: _buildStageChip('Placed', placedCount, Colors.amber.shade700, Icons.schedule)),
                    _buildDivider(),
                    Expanded(child: _buildStageChip('Preparing', preparingCount, Colors.orange.shade700, Icons.soup_kitchen)),
                    _buildDivider(),
                    Expanded(child: _buildStageChip('Ready', readyCount, Colors.blue.shade700, Icons.inventory_2)),
                    _buildDivider(),
                    Expanded(child: _buildStageChip('On The Way', onTheWayCount, Colors.purple.shade700, Icons.delivery_dining)),
                    _buildDivider(),
                    Expanded(child: _buildStageChip('Delivered', deliveredCount, AppColors.vegGreen, Icons.check_circle)),
                    _buildDivider(),
                    Expanded(child: _buildStageChip('Cancelled', cancelledCount, AppColors.nonVegRed, Icons.cancel)),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStageChip(String title, int count, Color color, IconData icon) {
    return InkWell(
      onTap: onStageTap != null ? () => onStageTap!(title) : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(height: 4),
            Text(
              '$count',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: color),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color.withOpacity(0.9)),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 8,
      height: 2,
      color: Colors.grey.shade300,
      margin: const EdgeInsets.symmetric(horizontal: 2),
    );
  }
}
