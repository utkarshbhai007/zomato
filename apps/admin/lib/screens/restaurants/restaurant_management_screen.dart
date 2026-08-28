import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'restaurant_kyc_modal.dart';
import 'restaurant_detail_modal.dart';

class RestaurantManagementScreen extends StatefulWidget {
  const RestaurantManagementScreen({super.key});

  @override
  State<RestaurantManagementScreen> createState() => _RestaurantManagementScreenState();
}

class _RestaurantManagementScreenState extends State<RestaurantManagementScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  String _selectedCity = 'All Cities';

  final List<AdminRestaurantModel> _restaurants = [
    // Pending
    const AdminRestaurantModel(
      id: 'rest_pending_1',
      ownerId: 'owner_99',
      ownerName: 'Sunil Mehra',
      ownerPhone: '+919876543299',
      ownerEmail: 'sunil.mehra@tandoorinights.com',
      name: 'Tandoori Nights & Grills',
      description: 'North Indian Kebabs and Tandoori Delicacies',
      cuisines: ['North Indian', 'Kebabs', 'Mughlai'],
      lat: 12.97,
      lng: 77.59,
      address: 'Koramangala 5th Block, Bengaluru',
      city: 'Bengaluru',
      status: 'pending',
      openingTime: '11:00 AM',
      closingTime: '11:00 PM',
      fssaiLicense: '11223344556677',
      gstinNumber: '29ABCDE1234F1Z5',
    ),
    const AdminRestaurantModel(
      id: 'rest_pending_2',
      ownerId: 'owner_98',
      ownerName: 'Deepak Rao',
      ownerPhone: '+919876543298',
      ownerEmail: 'deepak@udupibites.in',
      name: 'Udupi Sri Krishna Bhavan',
      description: 'Pure Vegetarian South Indian Tiffins',
      cuisines: ['South Indian', 'Pure Veg'],
      lat: 12.93,
      lng: 77.62,
      address: 'Indiranagar 12th Main, Bengaluru',
      city: 'Bengaluru',
      status: 'pending',
      openingTime: '07:00 AM',
      closingTime: '10:00 PM',
      fssaiLicense: '11223344998877',
      gstinNumber: '29AABCU1234D1Z2',
    ),

    // Active
    const AdminRestaurantModel(
      id: 'rest_01',
      ownerId: 'owner_01',
      ownerName: 'Farhan Akhtar',
      ownerPhone: '+919876543210',
      ownerEmail: 'farhan@spicejunction.com',
      name: 'Spice Junction Biryani',
      description: 'Authentic Hyderabadi Dum Biryani and Kebabs',
      cuisines: ['Biryani', 'Mughlai', 'North Indian'],
      lat: 12.9716,
      lng: 77.5946,
      address: 'Indiranagar 100ft Road, Bengaluru',
      city: 'Bengaluru',
      status: 'approved',
      commissionRate: 15.0,
      rating: 4.8,
      totalOrders: 1420,
      lifetimeGmvMinor: 92400000, // ₹9,24,000.00
      fssaiLicense: '11223344550011',
    ),
    const AdminRestaurantModel(
      id: 'rest_02',
      ownerId: 'owner_02',
      ownerName: 'Kunal Kapoor',
      ownerPhone: '+919876543212',
      ownerEmail: 'kunal@punjabgrill.com',
      name: 'Punjab Grill & Curry House',
      description: 'Rich Butter Chicken, Dal Makhani & Tandoori Kulchas',
      cuisines: ['North Indian', 'Curries', 'Tandoor'],
      lat: 12.9352,
      lng: 77.6245,
      address: 'Koramangala 4th Block, Bengaluru',
      city: 'Bengaluru',
      status: 'approved',
      commissionRate: 14.0,
      rating: 4.6,
      totalOrders: 980,
      lifetimeGmvMinor: 64200000, // ₹6,42,000.00
      fssaiLicense: '11223344550022',
    ),
    const AdminRestaurantModel(
      id: 'rest_03',
      ownerId: 'owner_03',
      ownerName: 'Sarah Thomas',
      ownerPhone: '+919876543213',
      ownerEmail: 'sarah@burgerhub.in',
      name: 'The Burger Hub & Shakes',
      description: 'Gourmet Smashed Burgers & Thick Shakes',
      cuisines: ['Fast Food', 'Burgers', 'Shakes'],
      lat: 12.9116,
      lng: 77.6476,
      address: 'HSR Layout Sector 3, Bengaluru',
      city: 'Bengaluru',
      status: 'approved',
      commissionRate: 16.0,
      rating: 4.5,
      totalOrders: 740,
      lifetimeGmvMinor: 38900000,
      fssaiLicense: '11223344550033',
    ),

    // Suspended
    const AdminRestaurantModel(
      id: 'rest_susp_01',
      ownerId: 'owner_susp_01',
      ownerName: 'Vikas Khanna',
      ownerPhone: '+919876543290',
      ownerEmail: 'vikas@delhidarbar.com',
      name: 'Delhi Darbar Express',
      description: 'Mughlai and Biryani Delicacies',
      cuisines: ['Mughlai', 'Biryani'],
      lat: 12.92,
      lng: 77.61,
      address: 'BTM Layout 2nd Stage, Bengaluru',
      city: 'Bengaluru',
      status: 'suspended',
      rejectionReason: 'Repeated expired food complaints and kitchen hygiene failure (#AUDIT_981)',
      fssaiLicense: '11223344550099',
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
    final pending = _restaurants.where((r) => r.status == 'pending').toList();
    final approved = _restaurants.where((r) => r.status == 'approved').toList();
    final suspended = _restaurants.where((r) => r.status == 'suspended').toList();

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
                const Text('RESTAURANT PARTNER MANAGEMENT', style: AppTypography.displayLarge),
                const SizedBox(height: 2),
                Text(
                  '${_restaurants.length} Total Partners • ${approved.length} Active • ${pending.length} Pending Review • ${suspended.length} Suspended',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Search & Filter Bar
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxWidth < 750;

                final searchField = TextField(
                  decoration: InputDecoration(
                    hintText: 'Search by Restaurant Name, Owner Phone, FSSAI Number...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val),
                );

                final cityFilter = DropdownButton<String>(
                  value: _selectedCity,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  items: ['All Cities', 'Bengaluru', 'Mumbai', 'Delhi NCR', 'Hyderabad']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedCity = val);
                  },
                );

                if (isCompact) {
                  return Column(
                    children: [
                      searchField,
                      const SizedBox(height: 10),
                      cityFilter,
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: searchField),
                    const SizedBox(width: 16),
                    cityFilter,
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Status Tab Navigation Bar
        TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: [
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Pending Approvals'),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: Colors.amber.shade700, borderRadius: BorderRadius.circular(10)),
                    child: Text('${pending.length}', style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            Tab(text: 'Active Partners (${approved.length})'),
            Tab(text: 'Suspended / Hold (${suspended.length})'),
          ],
        ),
        const SizedBox(height: 16),

        // Tab Views
        SizedBox(
          height: 600,
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildRestaurantList(pending, isPendingQueue: true),
              _buildRestaurantList(approved),
              _buildRestaurantList(suspended),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRestaurantList(List<AdminRestaurantModel> list, {bool isPendingQueue = false}) {
    final filtered = list.where((r) {
      final q = _searchQuery.toLowerCase();
      final matchesSearch = r.name.toLowerCase().contains(q) ||
          r.ownerName.toLowerCase().contains(q) ||
          r.ownerPhone.toLowerCase().contains(q) ||
          r.fssaiLicense.contains(q);

      if (!matchesSearch) return false;
      if (_selectedCity != 'All Cities' && r.city != _selectedCity) return false;

      return true;
    }).toList();

    if (filtered.isEmpty) {
      return const EmptyStateWidget(
        title: 'No Restaurants In This Queue',
        description: 'All partner stores have been reviewed and verified.',
      );
    }

    return ListView.builder(
      itemCount: filtered.length,
      itemBuilder: (context, idx) {
        final r = filtered[idx];

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.grey.shade200)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.restaurant, color: AppColors.primary, size: 24),
                ),
                const SizedBox(width: 14),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(r.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          const SizedBox(width: 8),
                          _buildStatusBadge(r.status),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text('${r.cuisines.join(", ")} • ${r.address}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      const SizedBox(height: 4),
                      Text('Owner: ${r.ownerName} (${r.ownerPhone}) • FSSAI: ${r.fssaiLicense}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                      if (r.rejectionReason != null) ...[
                        const SizedBox(height: 2),
                        Text('Reason: ${r.rejectionReason!}', style: const TextStyle(fontSize: 10, color: AppColors.nonVegRed, fontWeight: FontWeight.bold)),
                      ],
                    ],
                  ),
                ),

                // Commission & Stats
                if (!isPendingQueue)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(4)),
                          child: Text('${r.commissionRate.toStringAsFixed(1)}% Take-rate', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary)),
                        ),
                        const SizedBox(height: 4),
                        Text('⭐ ${r.rating} (${r.totalOrders} Orders)', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),

                // Action Buttons
                if (isPendingQueue)
                  ElevatedButton.icon(
                    icon: const Icon(Icons.fact_check, size: 16, color: Colors.white),
                    label: const Text('REVIEW KYC', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.white)),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.vegGreen),
                    onPressed: () {
                      RestaurantKycModal.show(
                        context,
                        restaurant: r,
                        onApprove: (approved) {
                          setState(() {
                            final i = _restaurants.indexWhere((item) => item.id == approved.id);
                            if (i != -1) _restaurants[i] = approved;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Restaurant "${r.name}" approved & live on customer marketplace!')),
                          );
                        },
                        onReject: (rejected) {
                          setState(() {
                            final i = _restaurants.indexWhere((item) => item.id == rejected.id);
                            if (i != -1) _restaurants[i] = rejected;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Restaurant "${r.name}" KYC rejected. Notification sent to partner.')),
                          );
                        },
                      );
                    },
                  )
                else
                  OutlinedButton(
                    onPressed: () {
                      RestaurantDetailModal.show(
                        context,
                        restaurant: r,
                        onUpdated: (updated) {
                          setState(() {
                            final i = _restaurants.indexWhere((item) => item.id == updated.id);
                            if (i != -1) _restaurants[i] = updated;
                          });
                        },
                      );
                    },
                    child: const Text('MANAGE STORE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                  ),
              ],
            ),
          ),
        );
      },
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
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(4)),
      child: Text(text, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: fg)),
    );
  }
}
