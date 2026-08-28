import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'order_cancellation_dialog.dart';

class AdminOrderAuditModel {
  final String id;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String deliveryAddress;
  final String restaurantId;
  final String restaurantName;
  final String? riderId;
  final String? riderName;
  final String? riderPhone;
  final String itemsSummary;
  final int subtotalMinor;
  final int discountMinor;
  final int deliveryFeeMinor;
  final int taxMinor;
  final int grandTotalMinor;
  final int commissionMinor;
  final int riderEarningMinor;
  final OrderStatus status;
  final String paymentMethod;
  final String paymentStatus; // 'PAID', 'PENDING_COD', 'REFUNDED'
  final DateTime createdAt;
  final String? cancellationReason;
  final String? adminRemarks;

  const AdminOrderAuditModel({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.deliveryAddress,
    required this.restaurantId,
    required this.restaurantName,
    this.riderId = 'rider_01',
    this.riderName = 'Rohan Sharma',
    this.riderPhone = '+919876543210',
    required this.itemsSummary,
    required this.subtotalMinor,
    this.discountMinor = 5000,
    this.deliveryFeeMinor = 4000,
    this.taxMinor = 3600,
    required this.grandTotalMinor,
    required this.commissionMinor,
    this.riderEarningMinor = 6500,
    required this.status,
    this.paymentMethod = 'Razorpay (Online UPI)',
    this.paymentStatus = 'PAID',
    required this.createdAt,
    this.cancellationReason,
    this.adminRemarks,
  });
}

class OrderDetailAuditModal extends StatefulWidget {
  final AdminOrderAuditModel order;
  final Function(AdminOrderAuditModel updated) onUpdated;

  const OrderDetailAuditModal({
    super.key,
    required this.order,
    required this.onUpdated,
  });

  static void show(
    BuildContext context, {
    required AdminOrderAuditModel order,
    required Function(AdminOrderAuditModel updated) onUpdated,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => OrderDetailAuditModal(
        order: order,
        onUpdated: onUpdated,
      ),
    );
  }

  @override
  State<OrderDetailAuditModal> createState() => _OrderDetailAuditModalState();
}

class _OrderDetailAuditModalState extends State<OrderDetailAuditModal> with SingleTickerProviderStateMixin {
  late AdminOrderAuditModel _order;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _order = widget.order;
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _handleCancelOrder() {
    OrderCancellationDialog.show(
      context,
      orderId: _order.id,
      grandTotalMinor: _order.grandTotalMinor,
      onConfirm: (reason, refundType, remarks) {
        final updated = AdminOrderAuditModel(
          id: _order.id,
          customerId: _order.customerId,
          customerName: _order.customerName,
          customerPhone: _order.customerPhone,
          deliveryAddress: _order.deliveryAddress,
          restaurantId: _order.restaurantId,
          restaurantName: _order.restaurantName,
          riderId: _order.riderId,
          riderName: _order.riderName,
          riderPhone: _order.riderPhone,
          itemsSummary: _order.itemsSummary,
          subtotalMinor: _order.subtotalMinor,
          discountMinor: _order.discountMinor,
          deliveryFeeMinor: _order.deliveryFeeMinor,
          taxMinor: _order.taxMinor,
          grandTotalMinor: _order.grandTotalMinor,
          commissionMinor: _order.commissionMinor,
          riderEarningMinor: 0,
          status: OrderStatus.cancelled,
          paymentMethod: _order.paymentMethod,
          paymentStatus: 'REFUNDED',
          createdAt: _order.createdAt,
          cancellationReason: '$reason ($refundType)',
          adminRemarks: remarks,
        );

        setState(() => _order = updated);
        widget.onUpdated(updated);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Order #${_order.id} cancelled. Refund processed to customer.')),
        );
      },
    );
  }

  void _handleReassignRider() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reassign Delivery Courier', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select an alternative active online courier near the restaurant:', style: TextStyle(fontSize: 12)),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.two_wheeler, color: AppColors.primary),
              title: const Text('Alex Thompson (0.8 km away)'),
              subtitle: const Text('KA-04-MB-1234 • 4.8 ⭐ • 78% Battery'),
              onTap: () {
                Navigator.pop(ctx);
                final updated = AdminOrderAuditModel(
                  id: _order.id,
                  customerId: _order.customerId,
                  customerName: _order.customerName,
                  customerPhone: _order.customerPhone,
                  deliveryAddress: _order.deliveryAddress,
                  restaurantId: _order.restaurantId,
                  restaurantName: _order.restaurantName,
                  riderId: 'rider_02',
                  riderName: 'Alex Thompson',
                  riderPhone: '+919876543220',
                  itemsSummary: _order.itemsSummary,
                  subtotalMinor: _order.subtotalMinor,
                  discountMinor: _order.discountMinor,
                  deliveryFeeMinor: _order.deliveryFeeMinor,
                  taxMinor: _order.taxMinor,
                  grandTotalMinor: _order.grandTotalMinor,
                  commissionMinor: _order.commissionMinor,
                  riderEarningMinor: _order.riderEarningMinor,
                  status: _order.status,
                  paymentMethod: _order.paymentMethod,
                  paymentStatus: _order.paymentStatus,
                  createdAt: _order.createdAt,
                  adminRemarks: 'Reassigned courier from Rohan Sharma to Alex Thompson by Dispatcher',
                );
                setState(() => _order = updated);
                widget.onUpdated(updated);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Courier reassigned to Alex Thompson.')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCancelled = _order.status == OrderStatus.cancelled;

    return Material(
      color: Colors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.90,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.receipt_long, color: AppColors.primary, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('#${_order.id}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, fontFamily: 'monospace')),
                            const SizedBox(width: 8),
                            StatusChip.orderStatus(_order.status),
                          ],
                        ),
                        Text('${_order.restaurantName} ➔ ${_order.customerName}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ],
                ),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const Divider(height: 16),

            // Financial Summary Pill
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Expanded(child: _buildStatItem('Bill Total', CurrencyFormatter.formatMinor(_order.grandTotalMinor), AppColors.primary)),
                  Expanded(child: _buildStatItem('Platform Take (15%)', CurrencyFormatter.formatMinor(_order.commissionMinor), AppColors.vegGreen)),
                  Expanded(child: _buildStatItem('Rider Payout', CurrencyFormatter.formatMinor(_order.riderEarningMinor), Colors.blue.shade700)),
                  Expanded(child: _buildStatItem('Payment', _order.paymentStatus, _order.paymentStatus == 'PAID' ? AppColors.vegGreen : AppColors.nonVegRed)),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Tab Bar
            TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              tabs: const [
                Tab(text: 'Full Timeline'),
                Tab(text: 'Itemized Receipt'),
                Tab(text: 'Customer & Courier'),
                Tab(text: 'Support & Dispatch'),
              ],
            ),
            const SizedBox(height: 10),

            // Tab Views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Tab 0: Chronological Order Timeline
                  ListView(
                    children: [
                      _buildTimelineTile('12:42 PM', 'Order Placed by Customer', 'Online payment via UPI (Razorpay #PAY_98124) verified', Icons.shopping_bag, AppColors.primary),
                      _buildTimelineTile('12:44 PM', 'Kitchen Accepted & Preparing', 'Estimated kitchen prep buffer set to 18 mins', Icons.soup_kitchen, Colors.orange.shade800),
                      _buildTimelineTile('12:46 PM', 'Courier Auto-Assigned', '${_order.riderName} (${_order.riderPhone}) accepted delivery request', Icons.two_wheeler, Colors.purple.shade700),
                      _buildTimelineTile('12:58 PM', 'Kitchen Marked Ready for Pickup', 'Meal packed and ready at dispatch counter', Icons.inventory_2, Colors.blue.shade700),
                      _buildTimelineTile('01:02 PM', 'Picked Up by Courier', 'Courier verified order receipt with kitchen staff', Icons.check_circle_outline, Colors.teal.shade700),
                      _buildTimelineTile('01:05 PM', 'Out for Delivery (In-Transit)', 'Courier moving towards delivery address (Indiranagar)', Icons.delivery_dining, Colors.indigo.shade700),
                      _buildTimelineTile('01:24 PM', 'Delivered Successfully', 'Handover confirmed via 4-digit Customer OTP #4291', Icons.task_alt, AppColors.vegGreen),
                    ],
                  ),

                  // Tab 1: Itemized Receipt & Split
                  ListView(
                    children: [
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade200)),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('ORDER ITEMS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.textSecondary)),
                              const SizedBox(height: 8),
                              _buildReceiptRow('2x Hyderabadi Chicken Dum Biryani', '₹ 640.00'),
                              _buildReceiptRow('1x Mirchi Ka Salan (Extra Portion)', '₹ 45.00'),
                              _buildReceiptRow('2x Thums Up (250ml Can)', '₹ 80.00'),
                              const Divider(height: 16),
                              _buildReceiptRow('Item Subtotal', CurrencyFormatter.formatMinor(_order.subtotalMinor), isBold: true),
                              _buildReceiptRow('Promotional Coupon (WELCOME50)', '- ${CurrencyFormatter.formatMinor(_order.discountMinor)}', color: AppColors.vegGreen),
                              _buildReceiptRow('Standard Delivery Fee', CurrencyFormatter.formatMinor(_order.deliveryFeeMinor)),
                              _buildReceiptRow('GST & Restaurant Packaging Taxes', CurrencyFormatter.formatMinor(_order.taxMinor)),
                              const Divider(height: 16),
                              _buildReceiptRow('Grand Total Paid', CurrencyFormatter.formatMinor(_order.grandTotalMinor), isBold: true, color: AppColors.primary),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Tab 2: Customer & Courier Profiles
                  ListView(
                    children: [
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade200)),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('CUSTOMER & DELIVERY LOCATION', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.textSecondary)),
                              const SizedBox(height: 8),
                              _buildInfoRow(Icons.person, 'Customer Name', _order.customerName),
                              _buildInfoRow(Icons.phone, 'Contact Phone', _order.customerPhone),
                              _buildInfoRow(Icons.location_on, 'Delivery Address', _order.deliveryAddress),
                              _buildInfoRow(Icons.note, 'Delivery Notes', 'Leave package at Flat 402 doorstep / Ring bell'),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade200)),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('ASSIGNED DELIVERY COURIER', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.textSecondary)),
                              const SizedBox(height: 8),
                              _buildInfoRow(Icons.two_wheeler, 'Courier Partner', '${_order.riderName} (${_order.riderPhone})'),
                              _buildInfoRow(Icons.electric_scooter, 'Vehicle', 'EV Scooter (KA-01-EQ-9876)'),
                              _buildInfoRow(Icons.verified, 'Delivery Verification', 'Customer OTP #4291 (Matched & Logged)'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Tab 3: Linked Support & Dispatch Interventions
                  ListView(
                    children: [
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade200)),
                        child: const Padding(
                          padding: EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('LINKED CUSTOMER SUPPORT TICKETS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.textSecondary)),
                              SizedBox(height: 8),
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(Icons.support_agent, color: AppColors.vegGreen),
                                title: Text('Ticket #TCK_8912: Missing Beverage Item', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                subtitle: Text('Instant wallet refund of ₹85.00 issued by support bot.', style: TextStyle(fontSize: 11)),
                                trailing: Text('RESOLVED', style: TextStyle(color: AppColors.vegGreen, fontWeight: FontWeight.bold, fontSize: 10)),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade200)),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('MANUAL DISPATCHER INTERVENTIONS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.textSecondary)),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  ElevatedButton.icon(
                                    icon: const Icon(Icons.alt_route, size: 16),
                                    label: const Text('REASSIGN COURIER', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                    onPressed: _handleReassignRider,
                                  ),
                                  const SizedBox(width: 10),
                                  OutlinedButton.icon(
                                    icon: const Icon(Icons.timer, size: 16),
                                    label: const Text('EXTEND PREP (+10M)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                    onPressed: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Kitchen prep extended by 10 mins. Customer ETA updated.')),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Footer Cancellation Bar
            if (!isCancelled)
              OutlinedButton.icon(
                icon: const Icon(Icons.cancel_outlined, color: AppColors.nonVegRed, size: 18),
                label: const Text('EMERGENCY ORDER CANCELLATION & REFUND', style: TextStyle(color: AppColors.nonVegRed, fontWeight: FontWeight.bold, fontSize: 12)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: AppColors.nonVegRed),
                ),
                onPressed: _handleCancelOrder,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color valueColor) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: valueColor)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildTimelineTile(String time, String title, String subtitle, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    Text(time, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: TextStyle(fontSize: 11, fontWeight: isBold ? FontWeight.bold : FontWeight.normal), overflow: TextOverflow.ellipsis)),
          Text(value, style: TextStyle(fontSize: 11, fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: color ?? AppColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 11, color: AppColors.textPrimary), overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}
