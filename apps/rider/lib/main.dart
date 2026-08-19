import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';

void main() {
  runApp(const RiderApp());
}

class RiderApp extends StatelessWidget {
  const RiderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rider Partner App',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: const RiderDashboardScreen(),
    );
  }
}

class RiderDashboardScreen extends StatefulWidget {
  const RiderDashboardScreen({super.key});

  @override
  State<RiderDashboardScreen> createState() => _RiderDashboardScreenState();
}

class _RiderDashboardScreenState extends State<RiderDashboardScreen> {
  bool _isOnline = true;
  int _currentTab = 0;
  final OrderRepository _orderRepo = MockOrderRepository();

  OrderModel? _activeJob = OrderModel(
    id: 'ORD_9988',
    customerId: 'cust_9',
    customerName: 'Ananya Verma',
    customerPhone: '+919988776655',
    restaurantId: 'rest_1',
    restaurantName: 'Spice Junction Biryani & Curry',
    riderId: 'rider_me',
    riderName: 'Rider Partner',
    riderPhone: '+919123456789',
    items: [
      const CartItemModel(
        item: MenuItemModel(
          id: 'i1',
          restaurantId: 'rest_1',
          categoryId: 'c1',
          name: 'Special Dum Biryani',
          description: '',
          priceMinor: 32000,
          isVeg: false,
        ),
        quantity: 1,
      ),
    ],
    subtotalMinor: 32000,
    discountMinor: 0,
    deliveryFeeMinor: 4000,
    taxMinor: 1600,
    grandTotalMinor: 37600,
    commissionMinor: 4800,
    riderEarningMinor: 3200, // ₹32.00
    status: OrderStatus.readyForPickup,
    paymentStatus: PaymentStatus.paid,
    paymentMethod: PaymentMethod.razorpay,
    deliveryAddress: const AddressModel(
      id: 'a9',
      userId: 'u9',
      label: 'Office',
      lat: 12.972,
      lng: 77.595,
      formattedAddress: 'MG Road Metro Station Area, Bengaluru',
    ),
    createdAt: DateTime.now(),
  );

  void _advanceJobStep(OrderStatus nextStatus) async {
    if (_activeJob == null) return;
    final res = await _orderRepo.updateOrderStatus(orderId: _activeJob!.id, newStatus: nextStatus);
    if (res.isSuccess) {
      setState(() {
        _activeJob = OrderModel(
          id: _activeJob!.id,
          customerId: _activeJob!.customerId,
          customerName: _activeJob!.customerName,
          customerPhone: _activeJob!.customerPhone,
          restaurantId: _activeJob!.restaurantId,
          restaurantName: _activeJob!.restaurantName,
          riderId: _activeJob!.riderId,
          riderName: _activeJob!.riderName,
          riderPhone: _activeJob!.riderPhone,
          items: _activeJob!.items,
          subtotalMinor: _activeJob!.subtotalMinor,
          discountMinor: _activeJob!.discountMinor,
          deliveryFeeMinor: _activeJob!.deliveryFeeMinor,
          taxMinor: _activeJob!.taxMinor,
          grandTotalMinor: _activeJob!.grandTotalMinor,
          commissionMinor: _activeJob!.commissionMinor,
          riderEarningMinor: _activeJob!.riderEarningMinor,
          status: nextStatus,
          paymentStatus: _activeJob!.paymentStatus,
          paymentMethod: _activeJob!.paymentMethod,
          deliveryAddress: _activeJob!.deliveryAddress,
          createdAt: _activeJob!.createdAt,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rider Delivery Partner'),
        actions: [
          Row(
            children: [
              Text(
                _isOnline ? 'ONLINE' : 'OFFLINE',
                style: AppTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.bold,
                  color: _isOnline ? AppColors.vegGreen : AppColors.nonVegRed,
                ),
              ),
              Switch(
                value: _isOnline,
                activeColor: AppColors.vegGreen,
                onChanged: (val) => setState(() => _isOnline = val),
              ),
            ],
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentTab,
        children: [
          // Active Job Tab
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!_isOnline)
                  const EmptyStateWidget(
                    title: 'You are Offline',
                    description: 'Turn your status switch to ONLINE to receive nearby food delivery jobs.',
                    icon: Icons.power_settings_new,
                  )
                else if (_activeJob == null)
                  const EmptyStateWidget(
                    title: 'Searching for Jobs nearby...',
                    description: 'Stay active. New orders near your location will trigger a notification.',
                    icon: Icons.search_outlined,
                  )
                else
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.successGreen.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'EARNING: ${CurrencyFormatter.formatMinor(_activeJob!.riderEarningMinor)}',
                                  style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.successGreen),
                                ),
                              ),
                              StatusChip.orderStatus(_activeJob!.status),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text('PICKUP RESTAURANT', style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary)),
                          Text(_activeJob!.restaurantName, style: AppTypography.titleMedium),
                          const SizedBox(height: 12),
                          Text('DELIVERY TO CUSTOMER', style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary)),
                          Text(_activeJob!.customerName, style: AppTypography.titleMedium),
                          Text(_activeJob!.deliveryAddress.formattedAddress, style: AppTypography.bodyMedium),
                          const Divider(height: 24),
                          Row(
                            children: [
                              const Icon(Icons.phone, size: 16, color: AppColors.infoBlue),
                              const SizedBox(width: 4),
                              Text('Call Customer: ${_activeJob!.customerPhone}', style: AppTypography.bodySmall),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Action Buttons based on delivery workflow
                          if (_activeJob!.status == OrderStatus.readyForPickup) ...[
                            AppButton(
                              text: 'CONFIRM ORDER PICKUP',
                              onPressed: () => _advanceJobStep(OrderStatus.pickedUp),
                            ),
                          ] else if (_activeJob!.status == OrderStatus.pickedUp) ...[
                            AppButton(
                              text: 'START DELIVERY TO CUSTOMER',
                              onPressed: () => _advanceJobStep(OrderStatus.onTheWay),
                            ),
                          ] else if (_activeJob!.status == OrderStatus.onTheWay) ...[
                            AppButton(
                              text: 'MARK AS DELIVERED & COMPLETE',
                              onPressed: () => _advanceJobStep(OrderStatus.delivered),
                            ),
                          ] else if (_activeJob!.status == OrderStatus.delivered) ...[
                            const Center(
                              child: Text(
                                'JOB COMPLETED! EARNING CREDITED.',
                                style: TextStyle(color: AppColors.successGreen, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Earnings Tab
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('TODAY EARNINGS', style: AppTypography.titleLarge),
              const SizedBox(height: 12),
              Card(
                color: AppColors.primaryLight,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text('Total Payout Credited', style: AppTypography.bodyMedium),
                      const SizedBox(height: 4),
                      Text(
                        '₹320.00',
                        style: AppTypography.displayLarge.copyWith(color: AppColors.primary),
                      ),
                      const SizedBox(height: 8),
                      const Text('10 Completed Deliveries Today', style: AppTypography.bodySmall),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentTab,
        onTap: (i) => setState(() => _currentTab = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.navigation), label: 'Active Job'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: 'Earnings'),
        ],
      ),
    );
  }
}
