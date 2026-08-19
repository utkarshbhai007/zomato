import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';

void main() {
  runApp(const RestaurantApp());
}

class RestaurantApp extends StatelessWidget {
  const RestaurantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Restaurant Partner App',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: const RestaurantDashboardScreen(),
    );
  }
}

class RestaurantDashboardScreen extends StatefulWidget {
  const RestaurantDashboardScreen({super.key});

  @override
  State<RestaurantDashboardScreen> createState() => _RestaurantDashboardScreenState();
}

class _RestaurantDashboardScreenState extends State<RestaurantDashboardScreen> {
  bool _isOpen = true;
  int _tabIndex = 0;
  final OrderRepository _orderRepo = MockOrderRepository();

  List<OrderModel> _orders = [
    OrderModel(
      id: 'ORD_1001',
      customerId: 'user_1',
      customerName: 'Rahul Sharma',
      customerPhone: '+919876543210',
      restaurantId: 'rest_1',
      restaurantName: 'Spice Junction Biryani',
      items: [
        const CartItemModel(
          item: MenuItemModel(
            id: 'm1',
            restaurantId: 'rest_1',
            categoryId: 'c1',
            name: 'Chicken Biryani',
            description: '',
            priceMinor: 30000,
            isVeg: false,
          ),
          quantity: 2,
        ),
      ],
      subtotalMinor: 60000,
      discountMinor: 5000,
      deliveryFeeMinor: 4000,
      taxMinor: 2750,
      grandTotalMinor: 61750,
      commissionMinor: 9000,
      riderEarningMinor: 3200,
      status: OrderStatus.placed,
      paymentStatus: PaymentStatus.paid,
      paymentMethod: PaymentMethod.razorpay,
      deliveryAddress: const AddressModel(
        id: 'a1',
        userId: 'u1',
        label: 'Home',
        lat: 12.97,
        lng: 77.59,
        formattedAddress: 'Indiranagar 100ft road',
      ),
      createdAt: DateTime.now(),
    ),
  ];

  void _updateStatus(String orderId, OrderStatus nextStatus) async {
    final res = await _orderRepo.updateOrderStatus(orderId: orderId, newStatus: nextStatus);
    setState(() {
      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index >= 0) {
        _orders[index] = OrderModel(
          id: _orders[index].id,
          customerId: _orders[index].customerId,
          customerName: _orders[index].customerName,
          customerPhone: _orders[index].customerPhone,
          restaurantId: _orders[index].restaurantId,
          restaurantName: _orders[index].restaurantName,
          items: _orders[index].items,
          subtotalMinor: _orders[index].subtotalMinor,
          discountMinor: _orders[index].discountMinor,
          deliveryFeeMinor: _orders[index].deliveryFeeMinor,
          taxMinor: _orders[index].taxMinor,
          grandTotalMinor: _orders[index].grandTotalMinor,
          commissionMinor: _orders[index].commissionMinor,
          riderEarningMinor: _orders[index].riderEarningMinor,
          status: nextStatus,
          paymentStatus: _orders[index].paymentStatus,
          paymentMethod: _orders[index].paymentMethod,
          deliveryAddress: _orders[index].deliveryAddress,
          createdAt: _orders[index].createdAt,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Restaurant Partner Portal'),
        actions: [
          Row(
            children: [
              Text(
                _isOpen ? 'STORE OPEN' : 'STORE CLOSED',
                style: AppTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.bold,
                  color: _isOpen ? AppColors.vegGreen : AppColors.nonVegRed,
                ),
              ),
              Switch(
                value: _isOpen,
                activeColor: AppColors.vegGreen,
                onChanged: (val) => setState(() => _isOpen = val),
              ),
            ],
          ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          // Orders Tab
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Summary cards
              Row(
                children: [
                  Expanded(child: _buildKpiCard('Today Orders', '${_orders.length}', AppColors.infoBlue)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildKpiCard('Today Sales', '₹617.50', AppColors.successGreen)),
                ],
              ),
              const SizedBox(height: 20),
              const Text('LIVE ORDERS MANAGEMENT', style: AppTypography.titleMedium),
              const SizedBox(height: 12),

              if (_orders.isEmpty)
                const EmptyStateWidget(
                  title: 'No Pending Orders',
                  description: 'New orders placed by customers will appear here instantly.',
                )
              else
                ..._orders.map((order) => Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Order #${order.id}', style: AppTypography.titleMedium),
                                StatusChip.orderStatus(order.status),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text('Customer: ${order.customerName} (${order.customerPhone})', style: AppTypography.bodyMedium),
                            Text('Address: ${order.deliveryAddress.formattedAddress}', style: AppTypography.bodySmall),
                            const Divider(height: 20),
                            ...order.items.map((i) => Text('• ${i.item.name} x ${i.quantity}', style: AppTypography.bodyLarge)),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Total: ${CurrencyFormatter.formatMinor(order.grandTotalMinor)}', style: AppTypography.titleMedium.copyWith(color: AppColors.primary)),
                                if (order.status == OrderStatus.placed) ...[
                                  AppButton(
                                    text: 'ACCEPT (20m)',
                                    width: 130,
                                    onPressed: () => _updateStatus(order.id, OrderStatus.accepted),
                                  ),
                                ] else if (order.status == OrderStatus.accepted) ...[
                                  AppButton(
                                    text: 'MARK PREPARING',
                                    width: 150,
                                    onPressed: () => _updateStatus(order.id, OrderStatus.preparing),
                                  ),
                                ] else if (order.status == OrderStatus.preparing) ...[
                                  AppButton(
                                    text: 'MARK READY',
                                    width: 130,
                                    onPressed: () => _updateStatus(order.id, OrderStatus.readyForPickup),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    )),
            ],
          ),

          // Menu Stock Toggle Tab
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('MENU AVAILABILITY & STOCK', style: AppTypography.titleLarge),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('Chicken Dum Biryani'),
                subtitle: const Text('₹320.00'),
                value: true,
                onChanged: (val) {},
              ),
              SwitchListTile(
                title: const Text('Paneer Tikka Biryani'),
                subtitle: const Text('₹280.00'),
                value: true,
                onChanged: (val) {},
              ),
              SwitchListTile(
                title: const Text('Garlic Butter Naan'),
                subtitle: const Text('₹60.00'),
                value: false,
                onChanged: (val) {},
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Live Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.restaurant_menu), label: 'Menu Stock'),
        ],
      ),
    );
  }

  Widget _buildKpiCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.bodySmall.copyWith(color: color, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(value, style: AppTypography.titleLarge.copyWith(color: color)),
        ],
      ),
    );
  }
}
