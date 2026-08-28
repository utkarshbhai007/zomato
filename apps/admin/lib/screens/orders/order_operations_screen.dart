import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'order_detail_audit_modal.dart';
import 'order_cancellation_dialog.dart';

class OrderOperationsScreen extends StatefulWidget {
  const OrderOperationsScreen({super.key});

  @override
  State<OrderOperationsScreen> createState() => _OrderOperationsScreenState();
}

class _OrderOperationsScreenState extends State<OrderOperationsScreen> {
  String _searchQuery = '';
  String _selectedStatus = 'All Statuses';
  String _selectedPayment = 'All Payments';
  String _selectedDate = 'Today';

  final List<AdminOrderAuditModel> _orders = [
    AdminOrderAuditModel(
      id: 'ORD_4891',
      customerId: 'user_01',
      customerName: 'Utkarsh Anand',
      customerPhone: '+919876543210',
      deliveryAddress: 'Indiranagar 100ft Road, Flat 402, Bengaluru',
      restaurantId: 'rest_01',
      restaurantName: 'Spice Junction Biryani',
      riderId: 'rider_01',
      riderName: 'Rohan Sharma',
      riderPhone: '+919876543210',
      itemsSummary: '2x Chicken Dum Biryani, 1x Mirchi Salan',
      subtotalMinor: 68500,
      grandTotalMinor: 71200, // ₹712.00
      commissionMinor: 10680, // ₹106.80
      status: OrderStatus.onTheWay,
      paymentMethod: 'Razorpay UPI (PAID)',
      paymentStatus: 'PAID',
      createdAt: DateTime.now().subtract(const Duration(minutes: 25)),
    ),
    AdminOrderAuditModel(
      id: 'ORD_4820',
      customerId: 'user_02',
      customerName: 'Priya Sharma',
      customerPhone: '+919876543211',
      deliveryAddress: 'Koramangala 5th Block, Bengaluru',
      restaurantId: 'rest_02',
      restaurantName: 'Punjab Grill & Curry House',
      riderId: 'rider_02',
      riderName: 'Alex Thompson',
      riderPhone: '+919876543220',
      itemsSummary: '1x Paneer Butter Masala, 3x Butter Naan',
      subtotalMinor: 45000,
      grandTotalMinor: 48500,
      commissionMinor: 7275,
      status: OrderStatus.preparing,
      paymentMethod: 'Razorpay Card (PAID)',
      paymentStatus: 'PAID',
      createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
    ),
    AdminOrderAuditModel(
      id: 'ORD_4710',
      customerId: 'user_03',
      customerName: 'Aakash Verma',
      customerPhone: '+919876543299',
      deliveryAddress: 'HSR Layout Sector 1, Bengaluru',
      restaurantId: 'rest_03',
      restaurantName: 'The Burger Hub & Shakes',
      riderId: null,
      riderName: null,
      riderPhone: null,
      itemsSummary: '2x Double Cheese Burger, 1x Fries',
      subtotalMinor: 36000,
      grandTotalMinor: 39000,
      commissionMinor: 5850,
      status: OrderStatus.placed,
      paymentMethod: 'Cash on Delivery (COD)',
      paymentStatus: 'PENDING_COD',
      createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
    AdminOrderAuditModel(
      id: 'ORD_4602',
      customerId: 'user_04',
      customerName: 'Sneha Patel',
      customerPhone: '+919876543214',
      deliveryAddress: 'Bandra West, Mumbai',
      restaurantId: 'rest_01',
      restaurantName: 'Spice Junction Biryani',
      riderId: 'rider_01',
      riderName: 'Rohan Sharma',
      riderPhone: '+919876543210',
      itemsSummary: '1x Veg Biryani, 2x Gulab Jamun',
      subtotalMinor: 31000,
      grandTotalMinor: 34000,
      commissionMinor: 5100,
      status: OrderStatus.delivered,
      paymentMethod: 'Razorpay UPI (PAID)',
      paymentStatus: 'PAID',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    AdminOrderAuditModel(
      id: 'ORD_4512',
      customerId: 'user_05',
      customerName: 'Rahul Deshmukh',
      customerPhone: '+919876543215',
      deliveryAddress: 'CyberHub, Gurgaon',
      restaurantId: 'rest_02',
      restaurantName: 'Punjab Grill & Curry House',
      riderId: null,
      riderName: null,
      riderPhone: null,
      itemsSummary: '1x Dal Makhani, 2x Roti',
      subtotalMinor: 22000,
      grandTotalMinor: 24500,
      commissionMinor: 0,
      status: OrderStatus.cancelled,
      paymentMethod: 'Razorpay UPI',
      paymentStatus: 'REFUNDED',
      cancellationReason: 'Kitchen equipment breakdown (Full Refund)',
      adminRemarks: 'Instant refund authorized by dispatcher lead',
      createdAt: DateTime.now().subtract(const Duration(hours: 6)),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // Multi-Dimensional Filtering
    final filtered = _orders.where((o) {
      final q = _searchQuery.toLowerCase();
      final matchesSearch = o.id.toLowerCase().contains(q) ||
          o.customerName.toLowerCase().contains(q) ||
          o.customerPhone.toLowerCase().contains(q) ||
          o.restaurantName.toLowerCase().contains(q) ||
          (o.riderName != null && o.riderName!.toLowerCase().contains(q));

      if (!matchesSearch) return false;

      if (_selectedStatus != 'All Statuses') {
        final statusStr = o.status.toValue().toLowerCase();
        if (_selectedStatus.toLowerCase() == 'placed' && statusStr != 'placed') return false;
        if (_selectedStatus.toLowerCase() == 'preparing' && statusStr != 'preparing') return false;
        if (_selectedStatus.toLowerCase() == 'on the way' && statusStr != 'on_the_way') return false;
        if (_selectedStatus.toLowerCase() == 'delivered' && statusStr != 'delivered') return false;
        if (_selectedStatus.toLowerCase() == 'cancelled' && statusStr != 'cancelled') return false;
      }

      if (_selectedPayment != 'All Payments' && o.paymentStatus != _selectedPayment) return false;

      return true;
    }).toList();

    final int placedCount = _orders.where((o) => o.status == OrderStatus.placed).length;
    final int preparingCount = _orders.where((o) => o.status == OrderStatus.preparing).length;
    final int activeDeliveryCount = _orders.where((o) => o.status == OrderStatus.onTheWay).length;
    final int deliveredCount = _orders.where((o) => o.status == OrderStatus.delivered).length;
    final int cancelledCount = _orders.where((o) => o.status == OrderStatus.cancelled).length;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('GLOBAL ORDER OPERATIONS & DISPATCH', style: AppTypography.displayLarge),
                const SizedBox(height: 2),
                Text(
                  '${_orders.length} Total Orders • $placedCount Placed • $preparingCount In Kitchen • $activeDeliveryCount Out For Delivery • $deliveredCount Delivered • $cancelledCount Cancelled',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Multi-Filter Toolbar Card
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxWidth < 800;

                final searchField = TextField(
                  decoration: InputDecoration(
                    hintText: 'Search Order ID (ORD_...), Customer, Restaurant, or Courier...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val),
                );

                final filterRow = Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButton<String>(
                      value: _selectedStatus,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      items: ['All Statuses', 'Placed', 'Preparing', 'On The Way', 'Delivered', 'Cancelled']
                          .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedStatus = val);
                      },
                    ),
                    const SizedBox(width: 10),
                    DropdownButton<String>(
                      value: _selectedPayment,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      items: ['All Payments', 'PAID', 'PENDING_COD', 'REFUNDED']
                          .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedPayment = val);
                      },
                    ),
                    const SizedBox(width: 10),
                    DropdownButton<String>(
                      value: _selectedDate,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      items: ['Today', 'Yesterday', 'Last 7 Days', 'This Month', 'All Time']
                          .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedDate = val);
                      },
                    ),
                  ],
                );

                if (isCompact) {
                  return Column(
                    children: [
                      searchField,
                      const SizedBox(height: 10),
                      SingleChildScrollView(scrollDirection: Axis.horizontal, child: filterRow),
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: searchField),
                    const SizedBox(width: 16),
                    filterRow,
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Order Operations List
        if (filtered.isEmpty)
          const EmptyStateWidget(
            title: 'No Orders Matching Filters',
            description: 'Try adjusting your status or search terms.',
          )
        else
          ...filtered.map((order) {
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.grey.shade200)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.receipt_long, color: AppColors.primary, size: 22),
                    ),
                    const SizedBox(width: 14),

                    // Order Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('#${order.id}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, fontFamily: 'monospace')),
                              const SizedBox(width: 8),
                              StatusChip.orderStatus(order.status),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text('${order.restaurantName} ➔ ${order.customerName} (${order.customerPhone})', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          Text(order.itemsSummary, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary), overflow: TextOverflow.ellipsis),
                          if (order.riderName != null) ...[
                            const SizedBox(height: 2),
                            Text('Courier: ${order.riderName!} (${order.riderPhone!})', style: const TextStyle(fontSize: 10, color: Colors.blueGrey, fontWeight: FontWeight.bold)),
                          ],
                        ],
                      ),
                    ),

                    // Financials
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(CurrencyFormatter.formatMinor(order.grandTotalMinor), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                          const SizedBox(height: 2),
                          Text(
                            order.paymentStatus,
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: order.paymentStatus == 'PAID' ? AppColors.vegGreen : (order.paymentStatus == 'REFUNDED' ? AppColors.nonVegRed : Colors.orange.shade800)),
                          ),
                          Text('${order.createdAt.hour}:${order.createdAt.minute.toString().padLeft(2, '0')}', style: const TextStyle(fontSize: 9, color: Colors.grey)),
                        ],
                      ),
                    ),

                    // Audit Action
                    OutlinedButton.icon(
                      icon: const Icon(Icons.troubleshoot, size: 16),
                      label: const Text('AUDIT ORDER', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                      onPressed: () {
                        OrderDetailAuditModal.show(
                          context,
                          order: order,
                          onUpdated: (updated) {
                            setState(() {
                              final idx = _orders.indexWhere((o) => o.id == updated.id);
                              if (idx != -1) _orders[idx] = updated;
                            });
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
