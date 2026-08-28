import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';

class OrderDetailSheet extends StatelessWidget {
  final OrderModel order;
  final Function(OrderStatus nextStatus) onUpdateStatus;
  final Function(String reason) onRejectOrder;
  final VoidCallback onContactSupport;

  const OrderDetailSheet({
    super.key,
    required this.order,
    required this.onUpdateStatus,
    required this.onRejectOrder,
    required this.onContactSupport,
  });

  static void show(
    BuildContext context, {
    required OrderModel order,
    required Function(OrderStatus nextStatus) onUpdateStatus,
    required Function(String reason) onRejectOrder,
    required VoidCallback onContactSupport,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => OrderDetailSheet(
        order: order,
        onUpdateStatus: (s) {
          Navigator.pop(ctx);
          onUpdateStatus(s);
        },
        onRejectOrder: (r) {
          Navigator.pop(ctx);
          onRejectOrder(r);
        },
        onContactSupport: () {
          Navigator.pop(ctx);
          onContactSupport();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int commissionMinor = (order.subtotalMinor * 0.15).toInt();
    final int netMerchantPayoutMinor = order.subtotalMinor - commissionMinor;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        top: 20,
        left: 20,
        right: 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Order #${order.id}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    Text(
                      'Placed at: ${order.createdAt.toLocal().toString().split(".")[0]}',
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ],
                ),
                StatusChip.orderStatus(order.status),
              ],
            ),
            const Divider(height: 20),

            // Customer Special Instructions
            if (order.deliveryInstructions != null && order.deliveryInstructions!.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.sticky_note_2_outlined, color: AppColors.primary, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Customer Cooking Note: "${order.deliveryInstructions}"',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            // Cooking Item Checklist
            const Text('KITCHEN DISHES CHECKLIST', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            ...order.items.map((it) => Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Text('${it.quantity}x', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.primary)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(it.item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            if (it.selectedAddOns.isNotEmpty)
                              Text(
                                'Add-ons: ${it.selectedAddOns.map((a) => a.name).join(", ")}',
                                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                              ),
                          ],
                        ),
                      ),
                      Text(CurrencyFormatter.formatMinor(it.itemTotalMinor), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    ],
                  ),
                )),
            const Divider(height: 20),

            // Delivery Partner Info (if assigned)
            const Text('DELIVERY PARTNER INFO', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FA),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.delivery_dining, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Rajesh Kumar (KA-05-EJ-1234)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        Text('⭐ 4.9 • On the way to outlet', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.phone, color: AppColors.primary),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Calling delivery partner (Masked number)...')),
                      );
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 20),

            // Financial Summary & Net Merchant Payout
            const Text('SETTLEMENT & COMMISSION SUMMARY', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Food Subtotal', style: TextStyle(fontSize: 12)),
                Text(CurrencyFormatter.formatMinor(order.subtotalMinor), style: const TextStyle(fontSize: 12)),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Platform Commission (15%)', style: TextStyle(fontSize: 12, color: AppColors.nonVegRed)),
                Text('- ${CurrencyFormatter.formatMinor(commissionMinor)}', style: const TextStyle(fontSize: 12, color: AppColors.nonVegRed)),
              ],
            ),
            const Divider(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Net Merchant Receivable', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                Text(
                  CurrencyFormatter.formatMinor(netMerchantPayoutMinor),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.vegGreen),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Action Stage CTAs
            if (order.status == OrderStatus.placed) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.nonVegRed),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => onRejectOrder('Item Out of Stock'),
                      child: const Text('REJECT ORDER', style: TextStyle(color: AppColors.nonVegRed, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.vegGreen,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => onUpdateStatus(OrderStatus.accepted),
                      child: const Text('ACCEPT ORDER ➔', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ] else if (order.status == OrderStatus.accepted) ...[
              AppButton(
                text: 'MARK KITCHEN PREPARING ➔',
                onPressed: () => onUpdateStatus(OrderStatus.preparing),
              ),
            ] else if (order.status == OrderStatus.preparing) ...[
              AppButton(
                text: 'MARK FOOD READY FOR PICKUP ➔',
                onPressed: () => onUpdateStatus(OrderStatus.readyForPickup),
              ),
            ] else if (order.status == OrderStatus.readyForPickup) ...[
              AppButton(
                text: 'CONFIRM RIDER HANDOVER (DISPATCH) ➔',
                onPressed: () => onUpdateStatus(OrderStatus.pickedUp),
              ),
            ],

            const SizedBox(height: 12),
            Center(
              child: TextButton.icon(
                icon: const Icon(Icons.help_outline, size: 16, color: AppColors.textSecondary),
                label: const Text('Report Issue / Udaan Merchant Support', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                onPressed: onContactSupport,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
