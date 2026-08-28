import 'dart:async';
import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';
import '../orders/incoming_order_alert_dialog.dart';
import '../orders/order_detail_sheet.dart';
import '../orders/order_history_screen.dart';
import '../menu/menu_management_screen.dart';
import '../offers/offers_management_screen.dart';
import '../reports/restaurant_reports_screen.dart';

class RestaurantDashboardScreen extends StatefulWidget {
  final VoidCallback? onLogout;
  final RestaurantModel? restaurant;
  final Function(int targetTab)? onNavigateTab;

  const RestaurantDashboardScreen({
    super.key,
    this.onLogout,
    this.restaurant,
    this.onNavigateTab,
  });

  @override
  State<RestaurantDashboardScreen> createState() => _RestaurantDashboardScreenState();
}

class _RestaurantDashboardScreenState extends State<RestaurantDashboardScreen> {
  bool _isOpen = true;
  int _selectedPipelineStage = 0; // 0: All, 1: Pending, 2: Preparing, 3: Ready, 4: Completed
  int _tabIndex = 0;

  final OrderRepository _orderRepo = FirestoreOrderRepository();
  final RestaurantRepository _restaurantRepo = FirestoreRestaurantRepository();
  StreamSubscription<List<OrderModel>>? _orderSub;
  StreamSubscription<List<MenuItemModel>>? _menuSub;

  List<MenuItemModel> _menuItems = [];
  List<OrderModel> _orders = [];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _orderSub = _orderRepo.streamAllOrders().listen((updatedList) {
      if (mounted) {
        setState(() => _orders = updatedList);
      }
    });
    _menuSub = _restaurantRepo.streamRestaurantMenuItems('rest_1').listen((items) {
      if (mounted && items.isNotEmpty) {
        setState(() => _menuItems = items);
      }
    });
  }

  @override
  void dispose() {
    _orderSub?.cancel();
    _menuSub?.cancel();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    final orderRes = await _orderRepo.getRestaurantOrders('rest_1');
    if (orderRes.isSuccess) {
      setState(() => _orders = orderRes.successOrNull!);
    }

    final menuRes = await _restaurantRepo.getRestaurantMenuItems('rest_1');
    if (menuRes.isSuccess && menuRes.successOrNull!.isNotEmpty) {
      setState(() => _menuItems = menuRes.successOrNull!);
    }
  }

  void _updateStatus(String orderId, OrderStatus nextStatus) async {
    final res = await _orderRepo.updateOrderStatus(orderId: orderId, newStatus: nextStatus);
    if (res.isSuccess) {
      _loadInitialData();
    }
  }

  void _acceptOrderDialog(String orderId) {
    int prepMinutes = 25;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDState) => AlertDialog(
          title: const Text('Accept Incoming Order?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Estimated kitchen preparation time:'),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [15, 20, 25, 35, 45].map((mins) {
                  final isSel = prepMinutes == mins;
                  return ChoiceChip(
                    label: Text('$mins m', style: TextStyle(fontSize: 11, color: isSel ? Colors.white : AppColors.textPrimary)),
                    selected: isSel,
                    selectedColor: AppColors.primary,
                    onSelected: (sel) {
                      if (sel) setDState(() => prepMinutes = mins);
                    },
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.vegGreen),
              onPressed: () {
                Navigator.pop(ctx);
                _updateStatus(orderId, OrderStatus.accepted);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Order accepted! Prep time set to $prepMinutes mins.')),
                );
              },
              child: const Text('CONFIRM ACCEPT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _rejectOrderDialog(String orderId) {
    String reason = 'Item Out of Stock';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject Order?'),
        content: StatefulBuilder(
          builder: (ctx, setDState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Select cancellation reason:'),
              const SizedBox(height: 8),
              DropdownButton<String>(
                value: reason,
                isExpanded: true,
                items: [
                  'Item Out of Stock',
                  'Kitchen at Max Capacity',
                  'Closing Early',
                  'Technical / Printer Issue',
                ].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setDState(() => reason = val);
                  }
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('BACK')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.nonVegRed),
            onPressed: () {
              Navigator.pop(ctx);
              _updateStatus(orderId, OrderStatus.cancelled);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Order rejected ($reason). Customer notified & refunded.')),
              );
            },
            child: const Text('CONFIRM REJECT', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showAddMenuItemDialog() {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    final priceController = TextEditingController();
    String category = 'Biryani';
    bool isVeg = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            top: 20,
            left: 20,
            right: 20,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Add New Menu Item', style: AppTypography.titleMedium),
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Dish Name', hintText: 'e.g. Special Chicken Dum Biryani'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: 'Description', hintText: 'e.g. Served with mirchi ka salan'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Price (₹)', prefixText: '₹ '),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: ['Biryani', 'Starters', 'Main Course', 'Breads', 'Beverages', 'Desserts']
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (val) => setModalState(() => category = val!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Is Vegetarian?'),
                value: isVeg,
                activeColor: AppColors.vegGreen,
                onChanged: (val) => setModalState(() => isVeg = val),
              ),
              const SizedBox(height: 16),
              AppButton(
                text: 'SAVE & ADD TO MENU',
                onPressed: () async {
                  final name = nameController.text.trim();
                  final priceStr = priceController.text.trim();
                  if (name.isEmpty || priceStr.isEmpty) return;

                  final priceDouble = double.tryParse(priceStr) ?? 100.0;
                  final newItem = MenuItemModel(
                    id: 'item_${DateTime.now().millisecondsSinceEpoch}',
                    restaurantId: 'rest_1',
                    categoryId: category.toLowerCase(),
                    name: name,
                    description: descController.text.trim(),
                    priceMinor: (priceDouble * 100).toInt(),
                    isVeg: isVeg,
                    isAvailable: true,
                  );

                  await _restaurantRepo.addMenuItem(newItem);
                  Navigator.pop(ctx);
                  _loadInitialData();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Item successfully added to menu!')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showOffersSheet() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OffersManagementScreen(
          restaurantId: widget.restaurant?.id ?? 'rest_1',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingOrders = _orders.where((o) => o.status == OrderStatus.placed).toList();
    final preparingOrders = _orders.where((o) => o.status == OrderStatus.accepted || o.status == OrderStatus.preparing).toList();
    final readyOrders = _orders.where((o) => o.status == OrderStatus.readyForPickup).toList();
    final completedOrders = _orders.where((o) => o.status == OrderStatus.delivered || o.status == OrderStatus.cancelled).toList();

    // Financial KPIs calculations
    final int grossSalesMinor = _orders.where((o) => o.status != OrderStatus.cancelled).fold(0, (sum, o) => sum + o.grandTotalMinor);
    final int todayCount = _orders.length;
    final int avgOrderMinor = todayCount > 0 ? (grossSalesMinor ~/ todayCount) : 0;
    final int commissionMinor = (grossSalesMinor * 0.15).toInt();
    final int netPayoutMinor = grossSalesMinor - commissionMinor;

    List<OrderModel> displayedOrders;
    switch (_selectedPipelineStage) {
      case 1:
        displayedOrders = pendingOrders;
        break;
      case 2:
        displayedOrders = preparingOrders;
        break;
      case 3:
        displayedOrders = readyOrders;
        break;
      case 4:
        displayedOrders = completedOrders;
        break;
      case 0:
      default:
        displayedOrders = _orders;
        break;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.restaurant?.name ?? 'Spice Junction Biryani & Curry',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary),
            ),
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _isOpen ? AppColors.vegGreen : AppColors.nonVegRed,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  _isOpen ? 'STORE OPEN (ACCEPTING ORDERS)' : 'STORE CLOSED (PAUSED)',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: _isOpen ? AppColors.vegGreen : AppColors.nonVegRed,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Row(
            children: [
              Text(
                _isOpen ? 'OPEN' : 'OFF',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: _isOpen ? AppColors.vegGreen : AppColors.textSecondary),
              ),
              Switch(
                value: _isOpen,
                activeColor: AppColors.vegGreen,
                onChanged: (val) {
                  setState(() => _isOpen = val);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(val ? '🟢 Outlet is now OPEN and visible to customers' : '🔴 Outlet is now CLOSED. Incoming orders paused.')),
                  );
                },
              ),
            ],
          ),
          IconButton(
            icon: const Badge(
              label: Text('1'),
              backgroundColor: AppColors.primary,
              child: Icon(Icons.notifications_outlined, color: AppColors.textPrimary),
            ),
            tooltip: 'Notifications',
            onPressed: () async {
              final notifRepo = MockNotificationRepository();
              final res = await notifRepo.getUserNotifications(widget.restaurant?.id ?? 'rest_01');
              if (context.mounted && res.isSuccess) {
                NotificationCenterSheet.show(
                  context,
                  notifications: res.successOrNull!,
                  onMarkAsRead: (id) => notifRepo.markAsRead(id),
                  onMarkAllAsRead: () => notifRepo.markAllAsRead(widget.restaurant?.id ?? 'rest_01'),
                  onClearAll: () => notifRepo.clearNotifications(widget.restaurant?.id ?? 'rest_01'),
                );
              }
            },
          ),
          if (widget.onLogout != null)
            IconButton(
              icon: const Icon(Icons.logout, color: AppColors.nonVegRed),
              tooltip: 'Logout',
              onPressed: widget.onLogout,
            ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          // Tab 0: Live Dashboard & Orders Pipeline
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // 1. Critical Alerts Banner (if pending > 0 or closed)
              if (!_isOpen)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.nonVegRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.nonVegRed.withOpacity(0.3)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: AppColors.nonVegRed, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Store is marked CLOSED. Customers cannot place new orders until you toggle Open.',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.nonVegRed),
                        ),
                      ),
                    ],
                  ),
                )
              else if (pendingOrders.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.primary.withOpacity(0.4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.notifications_active, color: AppColors.primary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '🚨 Action Required: ${pendingOrders.length} new orders waiting for kitchen acceptance (< 2 mins SLA).',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                ),

              // 2. Today's Financial & Sales Summary KPIs
              const Text("TODAY'S BUSINESS & EARNINGS", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _buildKpiCard('Gross Sales', CurrencyFormatter.formatMinor(grossSalesMinor), AppColors.primary)),
                  const SizedBox(width: 10),
                  Expanded(child: _buildKpiCard('Today Orders', '$todayCount orders', AppColors.vegGreen)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _buildKpiCard('Avg Order (AOV)', CurrencyFormatter.formatMinor(avgOrderMinor), Colors.purple)),
                  const SizedBox(width: 10),
                  Expanded(child: _buildKpiCard('Est. Net Payout', CurrencyFormatter.formatMinor(netPayoutMinor), Colors.teal)),
                ],
              ),
              const SizedBox(height: 16),

              // 3. Quick Access Shortcut Strip
              const Text("QUICK ACCESS & CONTROLS", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildShortcutButton(
                      icon: Icons.history,
                      label: 'Archive',
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => OrderHistoryScreen(orders: _orders)));
                      },
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _buildShortcutButton(
                      icon: Icons.restaurant_menu,
                      label: 'Menu Stock',
                      onTap: () => setState(() => _tabIndex = 1),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _buildShortcutButton(
                      icon: Icons.local_offer_outlined,
                      label: 'Offers',
                      onTap: _showOffersSheet,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _buildShortcutButton(
                      icon: Icons.analytics_outlined,
                      label: 'Settlements',
                      onTap: () => setState(() => _tabIndex = 2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 4. Order Pipeline Stage Chips
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('LIVE ORDERS PIPELINE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
                  Text('${displayedOrders.length} orders', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildPipelineChip(0, 'All (${_orders.length})'),
                    _buildPipelineChip(1, 'Pending (${pendingOrders.length})', isAlert: pendingOrders.isNotEmpty),
                    _buildPipelineChip(2, 'Preparing (${preparingOrders.length})'),
                    _buildPipelineChip(3, 'Ready (${readyOrders.length})'),
                    _buildPipelineChip(4, 'Completed (${completedOrders.length})'),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 5. Orders Pipeline List Cards
              if (displayedOrders.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text('No orders in this stage right now.', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                    ),
                  ),
                )
              else
                ...displayedOrders.map((ord) => _buildOrderPipelineCard(ord)),
            ],
          ),

          // Tab 1: Menu Management & Category Suite
          MenuManagementScreen(
            restaurantId: widget.restaurant?.id ?? 'rest_1',
            restaurantRepo: _restaurantRepo,
          ),

          // Tab 2: Financial Settlements & Reports
          RestaurantReportsScreen(
            restaurantId: widget.restaurant?.id ?? 'rest_1',
            orders: _orders,
          ),

          // Tab 3: Restaurant Profile & KYC
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('RESTAURANT PROFILE & KYC', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.restaurant?.name ?? 'Spice Junction Biryani & Curry', style: AppTypography.titleLarge),
                      Text(widget.restaurant?.cuisines.join(" • ") ?? 'North Indian • Biryani • Mughlai', style: AppTypography.bodyMedium),
                      const Divider(height: 20),
                      const Text('ADDRESS:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      Text(widget.restaurant?.address ?? '100ft Road, HAL 2nd Stage, Indiranagar, Bengaluru', style: const TextStyle(fontSize: 12)),
                      const SizedBox(height: 12),
                      const Text('FSSAI LICENSE:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      Text('${widget.restaurant?.fssaiLicense ?? "11223344556677"} (Verified & Active)', style: const TextStyle(fontSize: 12)),
                      const SizedBox(height: 12),
                      const Text('OPERATING HOURS:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      Text('${widget.restaurant?.openingTime ?? "11:00"} - ${widget.restaurant?.closingTime ?? "23:30"}', style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (widget.onLogout != null)
                OutlinedButton.icon(
                  icon: const Icon(Icons.logout, color: AppColors.nonVegRed),
                  label: const Text('LOG OUT OF MERCHANT ACCOUNT', style: TextStyle(color: AppColors.nonVegRed, fontWeight: FontWeight.bold, fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.nonVegRed),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: widget.onLogout,
                ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.restaurant_menu), label: 'Menu Stock'),
          BottomNavigationBarItem(icon: Icon(Icons.analytics_outlined), label: 'Settlements'),
          BottomNavigationBarItem(icon: Icon(Icons.storefront_outlined), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildPipelineChip(int stageIndex, String label, {bool isAlert = false}) {
    final isSelected = _selectedPipelineStage == stageIndex;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : (isAlert ? AppColors.nonVegRed : AppColors.textPrimary))),
        selected: isSelected,
        selectedColor: isAlert ? AppColors.nonVegRed : AppColors.primary,
        backgroundColor: isAlert ? AppColors.nonVegRed.withOpacity(0.1) : Colors.white,
        onSelected: (val) {
          if (val) setState(() => _selectedPipelineStage = stageIndex);
        },
      ),
    );
  }

  void _openOrderDetail(OrderModel ord) {
    OrderDetailSheet.show(
      context,
      order: ord,
      onUpdateStatus: (nextStatus) => _updateStatus(ord.id, nextStatus),
      onRejectOrder: (reason) {
        _updateStatus(ord.id, OrderStatus.cancelled);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Order rejected ($reason). Customer notified.')),
        );
      },
      onContactSupport: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Merchant Support desk ticket created for order.')),
        );
      },
    );
  }

  Widget _buildOrderPipelineCard(OrderModel ord) {
    final isPending = ord.status == OrderStatus.placed;
    final isPreparing = ord.status == OrderStatus.accepted || ord.status == OrderStatus.preparing;
    final isReady = ord.status == OrderStatus.readyForPickup;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: isPending ? AppColors.primaryLight.withOpacity(0.4) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isPending ? AppColors.primary : Colors.grey.shade200,
          width: isPending ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => _openOrderDetail(ord),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Order #${ord.id.substring(0, ord.id.length.clamp(0, 8))}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  StatusChip.orderStatus(ord.status),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${ord.items.map((i) => "${i.quantity}x ${i.item.name}").join(", ")}',
                style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
              ),
              if (ord.deliveryInstructions != null && ord.deliveryInstructions!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text('Note: "${ord.deliveryInstructions}"', style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: AppColors.primary)),
              ],
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${ord.paymentMethod.name.toUpperCase()} • ${CurrencyFormatter.formatMinor(ord.grandTotalMinor)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  if (isPending) ...[
                    Row(
                      children: [
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.nonVegRed),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          ),
                          onPressed: () => _rejectOrderDialog(ord.id),
                          child: const Text('REJECT', style: TextStyle(color: AppColors.nonVegRed, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.vegGreen,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          ),
                          onPressed: () => _acceptOrderDialog(ord.id),
                          child: const Text('ACCEPT ➔', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ] else if (isPreparing) ...[
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      ),
                      onPressed: () => _updateStatus(ord.id, OrderStatus.readyForPickup),
                      child: const Text('MARK READY ➔', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ] else if (isReady) ...[
                    const Text('Waiting for rider...', style: TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShortcutButton({required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 20),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildReportRow(String label, String value, {bool isRed = false, bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontSize: 13)),
        Text(
          value,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isRed ? AppColors.nonVegRed : (isBold ? AppColors.primary : AppColors.textPrimary),
            fontSize: isBold ? 15 : 13,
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
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
