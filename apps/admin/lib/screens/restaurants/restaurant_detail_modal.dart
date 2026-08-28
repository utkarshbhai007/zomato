import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'restaurant_kyc_modal.dart';

class RestaurantDetailModal extends StatefulWidget {
  final AdminRestaurantModel restaurant;
  final Function(AdminRestaurantModel updated) onUpdated;

  const RestaurantDetailModal({
    super.key,
    required this.restaurant,
    required this.onUpdated,
  });

  static void show(
    BuildContext context, {
    required AdminRestaurantModel restaurant,
    required Function(AdminRestaurantModel updated) onUpdated,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => RestaurantDetailModal(
        restaurant: restaurant,
        onUpdated: onUpdated,
      ),
    );
  }

  @override
  State<RestaurantDetailModal> createState() => _RestaurantDetailModalState();
}

class _RestaurantDetailModalState extends State<RestaurantDetailModal> with SingleTickerProviderStateMixin {
  late AdminRestaurantModel _restaurant;
  late TabController _tabController;
  late double _commissionRate;
  late TextEditingController _openingTimeCtrl;
  late TextEditingController _closingTimeCtrl;
  late TextEditingController _prepTimeCtrl;

  final List<Map<String, dynamic>> _menuItems = [
    {'name': 'Hyderabadi Chicken Dum Biryani', 'price': 32000, 'category': 'Biryani', 'isVeg': false, 'inStock': true, 'bestseller': true},
    {'name': 'Paneer Butter Masala', 'price': 24000, 'category': 'Curries', 'isVeg': true, 'inStock': true, 'bestseller': true},
    {'name': 'Butter Garlic Naan (2 pcs)', 'price': 8000, 'category': 'Breads', 'isVeg': true, 'inStock': true, 'bestseller': false},
    {'name': 'Tandoori Chicken Full', 'price': 45000, 'category': 'Starters', 'isVeg': false, 'inStock': false, 'bestseller': true},
    {'name': 'Gulab Jamun (2 pcs)', 'price': 7000, 'category': 'Desserts', 'isVeg': true, 'inStock': true, 'bestseller': false},
  ];

  final List<Map<String, dynamic>> _reviews = [
    {
      'customer': 'Aman Gupta',
      'rating': 5.0,
      'date': '2 days ago',
      'comment': 'Authentic taste! The biryani was piping hot and aromatic.',
      'status': 'Approved',
    },
    {
      'customer': 'Rohit K.',
      'rating': 1.0,
      'date': '4 days ago',
      'comment': 'Scam restaurant! Delivered stale food and refused refund.',
      'status': 'Flagged',
    },
    {
      'customer': 'Meera Sen',
      'rating': 4.0,
      'date': '1 week ago',
      'comment': 'Great portion size and fast packaging.',
      'status': 'Approved',
    },
  ];

  @override
  void initState() {
    super.initState();
    _restaurant = widget.restaurant;
    _commissionRate = _restaurant.commissionRate;
    _openingTimeCtrl = TextEditingController(text: _restaurant.openingTime);
    _closingTimeCtrl = TextEditingController(text: _restaurant.closingTime);
    _prepTimeCtrl = TextEditingController(text: '${_restaurant.averagePrepMinutes}');
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _openingTimeCtrl.dispose();
    _closingTimeCtrl.dispose();
    _prepTimeCtrl.dispose();
    super.dispose();
  }

  void _saveSettings() {
    final prepMins = int.tryParse(_prepTimeCtrl.text.trim()) ?? 20;
    final updated = AdminRestaurantModel(
      id: _restaurant.id,
      ownerId: _restaurant.ownerId,
      ownerName: _restaurant.ownerName,
      ownerPhone: _restaurant.ownerPhone,
      ownerEmail: _restaurant.ownerEmail,
      name: _restaurant.name,
      description: _restaurant.description,
      cuisines: _restaurant.cuisines,
      lat: _restaurant.lat,
      lng: _restaurant.lng,
      address: _restaurant.address,
      city: _restaurant.city,
      status: _restaurant.status,
      openingTime: _openingTimeCtrl.text.trim(),
      closingTime: _closingTimeCtrl.text.trim(),
      averagePrepMinutes: prepMins,
      fssaiLicense: _restaurant.fssaiLicense,
      gstinNumber: _restaurant.gstinNumber,
      bankAccountNumber: _restaurant.bankAccountNumber,
      bankIfsc: _restaurant.bankIfsc,
      commissionRate: _commissionRate,
      rating: _restaurant.rating,
      totalReviews: _restaurant.totalReviews,
      totalOrders: _restaurant.totalOrders,
      lifetimeGmvMinor: _restaurant.lifetimeGmvMinor,
    );

    setState(() => _restaurant = updated);
    widget.onUpdated(updated);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Settings and Commission (${_commissionRate.toStringAsFixed(1)}%) saved for "${_restaurant.name}".')),
    );
  }

  void _toggleSuspend() {
    final isSuspended = _restaurant.status == 'suspended';
    final newStatus = isSuspended ? 'approved' : 'suspended';

    final updated = AdminRestaurantModel(
      id: _restaurant.id,
      ownerId: _restaurant.ownerId,
      ownerName: _restaurant.ownerName,
      ownerPhone: _restaurant.ownerPhone,
      ownerEmail: _restaurant.ownerEmail,
      name: _restaurant.name,
      description: _restaurant.description,
      cuisines: _restaurant.cuisines,
      lat: _restaurant.lat,
      lng: _restaurant.lng,
      address: _restaurant.address,
      city: _restaurant.city,
      status: newStatus,
      openingTime: _restaurant.openingTime,
      closingTime: _restaurant.closingTime,
      averagePrepMinutes: _restaurant.averagePrepMinutes,
      fssaiLicense: _restaurant.fssaiLicense,
      gstinNumber: _restaurant.gstinNumber,
      bankAccountNumber: _restaurant.bankAccountNumber,
      bankIfsc: _restaurant.bankIfsc,
      commissionRate: _commissionRate,
      rating: _restaurant.rating,
      totalReviews: _restaurant.totalReviews,
      totalOrders: _restaurant.totalOrders,
      lifetimeGmvMinor: _restaurant.lifetimeGmvMinor,
      rejectionReason: isSuspended ? null : 'Suspended by platform administrator',
    );

    setState(() => _restaurant = updated);
    widget.onUpdated(updated);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(isSuspended ? 'Restaurant "${_restaurant.name}" has been reactivated.' : 'Restaurant "${_restaurant.name}" has been suspended.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isSuspended = _restaurant.status == 'suspended';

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
                      child: const Icon(Icons.storefront, color: AppColors.primary, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(_restaurant.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(width: 8),
                            _buildStatusBadge(_restaurant.status),
                          ],
                        ),
                        Text('${_restaurant.cuisines.join(", ")} • ${_restaurant.address}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ],
                ),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const Divider(height: 16),

            // Performance KPI Pill
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Expanded(child: _buildStatItem('Gross GMV', CurrencyFormatter.formatMinor(_restaurant.lifetimeGmvMinor), AppColors.primary)),
                  Expanded(child: _buildStatItem('Total Orders', '${_restaurant.totalOrders}', AppColors.textPrimary)),
                  Expanded(child: _buildStatItem('Rating', '⭐ ${_restaurant.rating}', Colors.amber.shade800)),
                  Expanded(child: _buildStatItem('Take-Rate', '${_commissionRate.toStringAsFixed(1)}%', AppColors.vegGreen)),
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
                Tab(text: 'Profile & Hours'),
                Tab(text: 'Menu Catalog'),
                Tab(text: 'Reviews Moderation'),
                Tab(text: 'Performance'),
              ],
            ),
            const SizedBox(height: 10),

            // Tab Views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Tab 0: Profile, Hours & Commission Override
                  ListView(
                    children: [
                      // Commission Rate Override Slider
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade200)),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Expanded(
                                    child: Text(
                                      'PLATFORM COMMISSION TAKE-RATE',
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(20)),
                                    child: Text(
                                      '${_commissionRate.toStringAsFixed(1)}% Commission',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.primary),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              const Text('Default tier is 15.0%. Override for high-volume enterprise chains.', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                              Slider(
                                value: _commissionRate,
                                min: 5.0,
                                max: 30.0,
                                divisions: 25,
                                activeColor: AppColors.primary,
                                label: '${_commissionRate.toStringAsFixed(1)}%',
                                onChanged: (val) => setState(() => _commissionRate = val),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Operating Timings & Kitchen Prep
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade200)),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('OPERATING HOURS & KITCHEN BUFFER', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _openingTimeCtrl,
                                      decoration: const InputDecoration(labelText: 'Opening Time', hintText: 'e.g. 11:00 AM', isDense: true),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextField(
                                      controller: _closingTimeCtrl,
                                      decoration: const InputDecoration(labelText: 'Closing Time', hintText: 'e.g. 11:00 PM', isDense: true),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextField(
                                      controller: _prepTimeCtrl,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(labelText: 'Avg Prep (mins)', hintText: '20', isDense: true),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Tab 1: Menu Catalog Review
                  ListView(
                    children: _menuItems.map((item) {
                      final bool isVeg = item['isVeg'] as bool;
                      final bool inStock = item['inStock'] as bool;
                      final bool bestseller = item['bestseller'] as bool;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        child: ListTile(
                          leading: Icon(
                            isVeg ? Icons.eco : Icons.kebab_dining,
                            color: isVeg ? AppColors.vegGreen : AppColors.nonVegRed,
                          ),
                          title: Row(
                            children: [
                              Expanded(child: Text(item['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12), overflow: TextOverflow.ellipsis)),
                              if (bestseller)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: Colors.amber.shade100, borderRadius: BorderRadius.circular(4)),
                                  child: const Text('BESTSELLER', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.brown)),
                                ),
                            ],
                          ),
                          subtitle: Text('${item['category']} • ${CurrencyFormatter.formatMinor(item['price'] as int)}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                          trailing: Switch(
                            value: inStock,
                            activeColor: AppColors.vegGreen,
                            onChanged: (val) {
                              setState(() => item['inStock'] = val);
                            },
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  // Tab 2: Reviews Moderation
                  ListView(
                    children: _reviews.map((rev) {
                      final String status = rev['status'] as String;
                      final bool isApproved = status == 'Approved';

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Text(rev['customer'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                      const SizedBox(width: 8),
                                      Text('⭐ ${rev['rating']}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.amber.shade800)),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: isApproved ? AppColors.vegGreen.withOpacity(0.1) : AppColors.nonVegRed.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(status, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: isApproved ? AppColors.vegGreen : AppColors.nonVegRed)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(rev['comment'] as String, style: const TextStyle(fontSize: 11, color: AppColors.textPrimary)),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(
                                    onPressed: () {
                                      setState(() => rev['status'] = 'Approved');
                                    },
                                    child: const Text('APPROVE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.vegGreen)),
                                  ),
                                  const SizedBox(width: 4),
                                  TextButton(
                                    onPressed: () {
                                      setState(() => rev['status'] = 'Flagged');
                                    },
                                    child: const Text('FLAG / HIDE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.nonVegRed)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  // Tab 3: Performance KPIs
                  ListView(
                    children: [
                      _buildPerformanceRow('Total Lifetime GMV Sales', CurrencyFormatter.formatMinor(_restaurant.lifetimeGmvMinor), Icons.monetization_on, AppColors.primary),
                      _buildPerformanceRow('Average Kitchen Prep Time', '${_restaurant.averagePrepMinutes} Minutes', Icons.timer, Colors.blue.shade700),
                      _buildPerformanceRow('Order Fulfillment Success Rate', '98.8%', Icons.check_circle, AppColors.vegGreen),
                      _buildPerformanceRow('Cancellation / Defect Rate', '1.2% (Healthy)', Icons.cancel, AppColors.nonVegRed),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Footer Save & Moderation Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: Icon(isSuspended ? Icons.storefront : Icons.pause_circle_outline, size: 16, color: isSuspended ? AppColors.vegGreen : AppColors.nonVegRed),
                    label: Text(isSuspended ? 'REACTIVATE STORE' : 'SUSPEND STORE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: isSuspended ? AppColors.vegGreen : AppColors.nonVegRed)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(color: isSuspended ? AppColors.vegGreen : AppColors.nonVegRed),
                    ),
                    onPressed: _toggleSuspend,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.save, color: Colors.white, size: 18),
                    label: const Text('SAVE CONFIG & COMMISSION ➔', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 14)),
                    onPressed: _saveSettings,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg = AppColors.vegGreen.withOpacity(0.12);
    Color fg = AppColors.vegGreen;
    String text = 'ACTIVE';

    if (status == 'pending') {
      bg = Colors.amber.shade100;
      fg = Colors.brown;
      text = 'PENDING KYC';
    } else if (status == 'suspended') {
      bg = AppColors.nonVegRed.withOpacity(0.12);
      fg = AppColors.nonVegRed;
      text = 'SUSPENDED';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: fg)),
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

  Widget _buildPerformanceRow(String title, String value, IconData icon, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 18),
        ),
        title: Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        trailing: Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
      ),
    );
  }
}
