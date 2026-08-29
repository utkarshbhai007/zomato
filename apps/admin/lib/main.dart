import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';
import 'screens/dashboard/dashboard_overview_screen.dart';
import 'screens/users/users_management_screen.dart';
import 'screens/restaurants/restaurant_management_screen.dart';
import 'screens/riders/rider_management_screen.dart';
import 'screens/orders/order_operations_screen.dart';
import 'screens/finance/finance_management_screen.dart';
import 'screens/marketing/marketing_management_screen.dart';
import 'screens/support/support_management_screen.dart';
import 'screens/settings/settings_management_screen.dart';

void main() {
  runApp(const AdminWebDashboard());
}

class AdminWebDashboard extends StatelessWidget {
  const AdminWebDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PriBite Admin Portal',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: const AdminMainLayout(),
    );
  }
}

class AdminMainLayout extends StatefulWidget {
  const AdminMainLayout({super.key});

  @override
  State<AdminMainLayout> createState() => _AdminMainLayoutState();
}

class _AdminMainLayoutState extends State<AdminMainLayout> {
  int _selectedNavIndex = 0;
  final SupportRepository _supportRepo = MockSupportRepository();
  final OrderRepository _orderRepo = FirestoreOrderRepository();
  final TextEditingController _agentReplyController = TextEditingController();

  List<SupportTicketModel> _tickets = [];
  SupportTicketModel? _selectedTicket;
  List<SupportMessageModel> _messages = [];
  List<OrderModel> _liveOrders = [];

  final List<RestaurantModel> _pendingRestaurants = [
    const RestaurantModel(
      id: 'rest_pending_1',
      ownerId: 'owner_99',
      name: 'Tandoori Nights & Grills',
      description: 'North Indian Kebabs and Tandoori Delicacies',
      cuisines: ['North Indian', 'Kebabs'],
      lat: 12.97,
      lng: 77.59,
      address: 'Koramangala 5th Block, Bengaluru',
      status: RestaurantStatus.pending,
      openingTime: '11:00',
      closingTime: '23:00',
      fssaiLicense: '11223344556677',
    ),
  ];

  final List<RiderModel> _pendingRiders = [
    const RiderModel(
      uid: 'rider_pending_1',
      name: 'Vikram Singh',
      phone: '+919876543299',
      vehicleType: 'EV Scooter (Ather 450X)',
      vehicleNumber: 'KA-03-HA-4512',
      licenseNumber: 'KA0320200012345',
      status: RiderStatus.pendingKyc,
      currentLat: 12.9716,
      currentLng: 77.5946,
      rating: 5.0,
      totalDeliveries: 0,
    ),
  ];

  final List<CouponModel> _coupons = [
    CouponModel(
      id: 'c1',
      code: 'WELCOME50',
      type: CouponType.flat,
      value: 5000,
      minOrderValueMinor: 20000,
      validFrom: DateTime.now().subtract(const Duration(days: 5)),
      validUntil: DateTime.now().add(const Duration(days: 30)),
    ),
    CouponModel(
      id: 'c2',
      code: 'PRIBITE100',
      type: CouponType.flat,
      value: 10000,
      minOrderValueMinor: 30000,
      validFrom: DateTime.now().subtract(const Duration(days: 2)),
      validUntil: DateTime.now().add(const Duration(days: 45)),
    ),
  ];

  double _commissionRate = 15.0;
  double _deliveryFee = 40.0;
  bool _maintenanceMode = false;

  @override
  void initState() {
    super.initState();
    _loadTickets();
    _loadLiveOrders();
  }

  Future<void> _loadLiveOrders() async {
    final res = await _orderRepo.getCustomerOrders('user_demo');
    if (res.isSuccess) {
      setState(() => _liveOrders = res.successOrNull!);
    }
  }

  Future<void> _loadTickets() async {
    final res = await _supportRepo.getAllTickets();
    if (res.isSuccess) {
      setState(() {
        _tickets = res.successOrNull!;
        if (_tickets.isNotEmpty) {
          _selectedTicket = _tickets.first;
          _loadMessages(_selectedTicket!.id);
        }
      });
    }
  }

  Future<void> _loadMessages(String ticketId) async {
    final res = await _supportRepo.getTicketMessages(ticketId);
    if (res.isSuccess) {
      setState(() => _messages = res.successOrNull!);
    }
  }

  Future<void> _sendAgentReply() async {
    if (_selectedTicket == null || _agentReplyController.text.trim().isEmpty) return;
    final text = _agentReplyController.text.trim();
    _agentReplyController.clear();

    final res = await _supportRepo.sendMessage(
      ticketId: _selectedTicket!.id,
      senderId: 'agent_admin',
      senderName: 'PriBite Operations Lead',
      senderRole: UserRole.supportAgent,
      message: text,
    );

    if (res.isSuccess) {
      _loadMessages(_selectedTicket!.id);
    }
  }

  void _showAddCouponDialog() {
    final codeCtrl = TextEditingController();
    final valueCtrl = TextEditingController();
    final minValCtrl = TextEditingController(text: '200');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Promotional Coupon'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: codeCtrl,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'Coupon Code *', hintText: 'e.g. FESTIVE20'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: valueCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Discount Value (₹) *', hintText: 'e.g. 50'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: minValCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Min Order Value (₹)', hintText: 'e.g. 200'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
          ElevatedButton(
            onPressed: () {
              if (codeCtrl.text.isNotEmpty && valueCtrl.text.isNotEmpty) {
                final val = double.tryParse(valueCtrl.text) ?? 50.0;
                final minVal = double.tryParse(minValCtrl.text) ?? 200.0;
                setState(() {
                  _coupons.add(CouponModel(
                    id: 'c_${DateTime.now().millisecondsSinceEpoch}',
                    code: codeCtrl.text.trim().toUpperCase(),
                    type: CouponType.flat,
                    value: (val * 100).round(),
                    minOrderValueMinor: (minVal * 100).round(),
                    validFrom: DateTime.now(),
                    validUntil: DateTime.now().add(const Duration(days: 30)),
                  ));
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Coupon "${codeCtrl.text.toUpperCase()}" created & live!')),
                );
              }
            },
            child: const Text('CREATE COUPON'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          NavigationRail(
            selectedIndex: _selectedNavIndex,
            onDestinationSelected: (i) => setState(() => _selectedNavIndex = i),
            extended: MediaQuery.of(context).size.width > 900,
            leading: const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Row(
                children: [
                  Icon(Icons.fastfood, color: AppColors.primary, size: 28),
                  SizedBox(width: 8),
                  Text('PriBite Admin', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary)),
                ],
              ),
            ),
            destinations: const [
              NavigationRailDestination(icon: Icon(Icons.dashboard_outlined), label: Text('Dashboard KPIs')),
              NavigationRailDestination(icon: Icon(Icons.people_alt_outlined), label: Text('User Management')),
              NavigationRailDestination(icon: Icon(Icons.store_mall_directory_outlined), label: Text('Restaurants KYC')),
              NavigationRailDestination(icon: Icon(Icons.two_wheeler_outlined), label: Text('Riders KYC')),
              NavigationRailDestination(icon: Icon(Icons.receipt_long_outlined), label: Text('Order Operations')),
              NavigationRailDestination(icon: Icon(Icons.account_balance_outlined), label: Text('Finance & Settlements')),
              NavigationRailDestination(icon: Icon(Icons.local_offer_outlined), label: Text('Coupons & Banners')),
              NavigationRailDestination(icon: Icon(Icons.support_agent_outlined), label: Text('Support Tickets')),
              NavigationRailDestination(icon: Icon(Icons.settings_outlined), label: Text('Platform Settings')),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1),

          // Main Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: IndexedStack(
                index: _selectedNavIndex,
                children: [
                  // Tab 0: Executive Dashboard Overview
                  DashboardOverviewScreen(
                    onNavigateToRestaurants: () => setState(() => _selectedNavIndex = 2),
                    onNavigateToRiders: () => setState(() => _selectedNavIndex = 3),
                    onNavigateToOrders: () => setState(() => _selectedNavIndex = 4),
                  ),

                  // Tab 1: User Management
                  const UsersManagementScreen(),

                  // Tab 2: Restaurant Management & KYC
                  const RestaurantManagementScreen(),

                  // Tab 3: Rider Fleet Management & KYC
                  const RiderManagementScreen(),

                  // Tab 4: Global Order Operations & Dispatch
                  const OrderOperationsScreen(),

                  // Tab 5: Finance & Settlements Ledger
                  const FinanceManagementScreen(),

                  // Tab 6: Marketing, Coupons & Promotional Banners
                  const MarketingManagementScreen(),

                  // Tab 7: Support Desk & Omnichannel Disputes
                  const SupportManagementScreen(),

                  // Tab 8: Platform Settings & Global Configurations
                  const SettingsManagementScreen(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(icon, color: color, size: 24),
              ],
            ),
            const SizedBox(height: 12),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: AppTypography.headlineMedium.copyWith(color: color)),
            ),
          ],
        ),
      ),
    );
  }
}
