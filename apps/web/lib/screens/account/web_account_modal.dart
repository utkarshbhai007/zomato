import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';

class WebAccountModal extends StatefulWidget {
  final Function(OrderModel order) onReorder;

  const WebAccountModal({
    super.key,
    required this.onReorder,
  });

  static Future<void> show(BuildContext context, {required Function(OrderModel order) onReorder}) {
    return showDialog(
      context: context,
      builder: (ctx) => WebAccountModal(onReorder: onReorder),
    );
  }

  @override
  State<WebAccountModal> createState() => _WebAccountModalState();
}

class _WebAccountModalState extends State<WebAccountModal> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<OrderModel> _pastOrders = [
    OrderModel(
      id: 'ORD_4891',
      customerId: 'user_web_01',
      customerName: 'Utkarsh Anand',
      customerPhone: '+919876543210',
      restaurantId: 'rest_01',
      restaurantName: 'Spice Junction Biryani',
      items: const [
        CartItemModel(
          item: MenuItemModel(id: 'm1', restaurantId: 'rest_01', categoryId: 'Biryani', name: 'Hyderabadi Chicken Dum Biryani', description: 'Freshly cooked', priceMinor: 32000, isVeg: false),
          quantity: 2,
        ),
        CartItemModel(
          item: MenuItemModel(id: 'm2', restaurantId: 'rest_01', categoryId: 'Beverages', name: 'Thums Up Can 300ml', description: 'Chilled drink', priceMinor: 4000, isVeg: true),
          quantity: 2,
        ),
      ],
      subtotalMinor: 72000,
      discountMinor: 10000,
      deliveryFeeMinor: 3500,
      taxMinor: 3600,
      grandTotalMinor: 71200,
      commissionMinor: 10680,
      riderEarningMinor: 6500,
      status: OrderStatus.delivered,
      paymentStatus: PaymentStatus.paid,
      paymentMethod: PaymentMethod.razorpay,
      deliveryAddress: const AddressModel(id: 'a1', userId: 'user_web_01', label: 'Home', formattedAddress: 'Indiranagar 100ft Road, Bengaluru', lat: 12.97, lng: 77.59),
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 650,
        height: 600,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.primary,
                      radius: 20,
                      child: Text('UA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                    ),
                    SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Utkarsh Anand', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('+91 98765 43210 • utkarsh@zomato-web.com', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ],
                ),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const Divider(height: 20),

            // Tab Bar
            TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              tabs: const [
                Tab(text: 'Past Orders'),
                Tab(text: 'Saved Addresses'),
                Tab(text: 'Wallet & Payments'),
              ],
            ),
            const SizedBox(height: 12),

            // Tab View
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Tab 0: Past Orders
                  ListView.builder(
                    itemCount: _pastOrders.length,
                    itemBuilder: (context, idx) {
                      final order = _pastOrders[idx];
                      return Card(
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.grey.shade200)),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('#${order.id}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, fontFamily: 'monospace')),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(color: AppColors.vegGreen.withOpacity(0.12), borderRadius: BorderRadius.circular(4)),
                                    child: const Text('DELIVERED', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.vegGreen)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(order.items.map((i) => '${i.quantity}x ${i.item.name}').join(', '), style: const TextStyle(fontSize: 12)),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Total: ${CurrencyFormatter.formatMinor(order.grandTotalMinor)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), visualDensity: VisualDensity.compact),
                                    onPressed: () {
                                      widget.onReorder(order);
                                      Navigator.pop(context);
                                    },
                                    child: const Text('REORDER ➔', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  // Tab 1: Saved Addresses
                  ListView(
                    children: [
                      _buildAddressCard('Home (Default)', 'Indiranagar 100ft Road, Bengaluru, Karnataka 560038'),
                      _buildAddressCard('Work / Office', 'RMZ Infinity, Old Madras Road, Bengaluru 560016'),
                    ],
                  ),

                  // Tab 2: Wallet & Payments
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xFFE23744), Color(0xFF991B1B)]),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('ZOMATO WEB WALLET', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
                                  SizedBox(height: 4),
                                  Text('₹ 2,500.00', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                                ],
                              ),
                              Icon(Icons.account_balance_wallet, size: 36, color: Colors.white70),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text('SAVED PAYMENT METHODS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        const SizedBox(height: 8),
                        ListTile(
                          leading: const Icon(Icons.credit_card, color: AppColors.primary),
                          title: const Text('HDFC Bank Debit Card (•••• 8912)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          subtitle: const Text('Expires 08/29', style: TextStyle(fontSize: 10)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressCard(String label, String address) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.grey.shade200)),
      child: ListTile(
        leading: const Icon(Icons.place, color: AppColors.primary),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        subtitle: Text(address, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ),
    );
  }
}
