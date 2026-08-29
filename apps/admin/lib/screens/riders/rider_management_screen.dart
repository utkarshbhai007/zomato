import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'rider_kyc_modal.dart';
import 'rider_detail_modal.dart';

class RiderManagementScreen extends StatefulWidget {
  const RiderManagementScreen({super.key});

  @override
  State<RiderManagementScreen> createState() => _RiderManagementScreenState();
}

class _RiderManagementScreenState extends State<RiderManagementScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  String _dutyFilter = 'All Duty';
  String _vehicleFilter = 'All Types';

  final List<AdminRiderModel> _riders = [
    // Pending KYC
    const AdminRiderModel(
      uid: 'rider_pending_1',
      name: 'Vikram Singh',
      phone: '+919876543299',
      email: 'vikram.singh@rider.pribite.com',
      vehicleType: 'EV Scooter (Ather 450X)',
      vehicleNumber: 'KA-03-HA-4512',
      licenseNumber: 'KA0320200012345',
      nationalIdNumber: 'XXXX-XXXX-9812',
      status: 'pendingKyc',
      isOnline: false,
      totalDeliveries: 0,
      totalEarningsMinor: 0,
    ),
    const AdminRiderModel(
      uid: 'rider_pending_2',
      name: 'Manoj Kumar',
      phone: '+919876543297',
      email: 'manoj.kumar@rider.pribite.com',
      vehicleType: 'Motorcycle (Hero Splendor)',
      vehicleNumber: 'KA-05-EJ-8921',
      licenseNumber: 'KA0520190098765',
      nationalIdNumber: 'XXXX-XXXX-4412',
      status: 'pendingKyc',
      isOnline: false,
      totalDeliveries: 0,
      totalEarningsMinor: 0,
    ),

    // Active Fleet
    const AdminRiderModel(
      uid: 'rider_01',
      name: 'Rohan Sharma',
      phone: '+919876543210',
      email: 'rohan.sharma@rider.pribite.com',
      vehicleType: 'EV Scooter (Ola S1 Pro)',
      vehicleNumber: 'KA-01-EQ-9876',
      licenseNumber: 'KA0120180011223',
      status: 'active',
      isOnline: true,
      isBusy: true,
      currentLat: 12.9716,
      currentLng: 77.5946,
      batteryPercent: 92,
      rating: 4.9,
      totalDeliveries: 412,
      totalEarningsMinor: 2845000,
    ),
    const AdminRiderModel(
      uid: 'rider_02',
      name: 'Alex Thompson',
      phone: '+919876543220',
      email: 'alex.t@rider.pribite.com',
      vehicleType: 'Motorcycle (Honda Activa)',
      vehicleNumber: 'KA-04-MB-1234',
      licenseNumber: 'KA0420210044556',
      status: 'active',
      isOnline: true,
      isBusy: false,
      currentLat: 12.9352,
      currentLng: 77.6245,
      batteryPercent: 78,
      rating: 4.8,
      totalDeliveries: 340,
      totalEarningsMinor: 2210000,
    ),
    const AdminRiderModel(
      uid: 'rider_03',
      name: 'Suresh Raina',
      phone: '+919876543230',
      email: 'suresh.r@rider.pribite.com',
      vehicleType: 'Bicycle (Hero Electric)',
      vehicleNumber: 'CYCLE-KA-091',
      licenseNumber: 'KA0220190077889',
      status: 'active',
      isOnline: false,
      isBusy: false,
      currentLat: 12.9116,
      currentLng: 77.6476,
      batteryPercent: 65,
      rating: 4.7,
      totalDeliveries: 180,
      totalEarningsMinor: 1150000,
    ),

    // Suspended
    const AdminRiderModel(
      uid: 'rider_susp_01',
      name: 'Rajesh Patil',
      phone: '+919876543290',
      email: 'rajesh.p@rider.pribite.com',
      vehicleType: 'Motorcycle (Bajaj Pulsar)',
      vehicleNumber: 'KA-51-AB-9988',
      licenseNumber: 'KA5120150099887',
      status: 'suspended',
      isOnline: false,
      isBusy: false,
      rating: 3.2,
      totalDeliveries: 45,
      rejectionReason: 'Repeated customer food tampering & COD theft investigation (#INC_9912)',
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
    final pending = _riders.where((r) => r.status == 'pendingKyc').toList();
    final active = _riders.where((r) => r.status == 'active').toList();
    final suspended = _riders.where((r) => r.status == 'suspended').toList();
    final int onlineCount = _riders.where((r) => r.status == 'active' && r.isOnline).length;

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
                const Text('RIDER FLEET OPERATIONS & KYC', style: AppTypography.displayLarge),
                const SizedBox(height: 2),
                Text(
                  '${_riders.length} Registered Couriers • $onlineCount On Duty Online 🟢 • ${pending.length} Pending KYC • ${suspended.length} Suspended',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Search & Filter Toolbar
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
                    hintText: 'Search by Rider Name, Phone (+91), Driving License, or RC...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val),
                );

                final filters = Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButton<String>(
                      value: _dutyFilter,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      items: ['All Duty', 'Online Only', 'Offline Only'].map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _dutyFilter = val);
                      },
                    ),
                    const SizedBox(width: 12),
                    DropdownButton<String>(
                      value: _vehicleFilter,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      items: ['All Types', 'EV Scooter', 'Motorcycle', 'Bicycle'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _vehicleFilter = val);
                      },
                    ),
                  ],
                );

                if (isCompact) {
                  return Column(
                    children: [
                      searchField,
                      const SizedBox(height: 10),
                      filters,
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: searchField),
                    const SizedBox(width: 16),
                    filters,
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
                  const Text('Pending KYC Approvals'),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: Colors.amber.shade700, borderRadius: BorderRadius.circular(10)),
                    child: Text('${pending.length}', style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            Tab(text: 'Active Fleet (${active.length})'),
            Tab(text: 'Suspended Fleet (${suspended.length})'),
          ],
        ),
        const SizedBox(height: 16),

        // Tab Views
        SizedBox(
          height: 600,
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildRiderList(pending, isPendingQueue: true),
              _buildRiderList(active),
              _buildRiderList(suspended),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRiderList(List<AdminRiderModel> list, {bool isPendingQueue = false}) {
    final filtered = list.where((r) {
      final q = _searchQuery.toLowerCase();
      final matchesSearch = r.name.toLowerCase().contains(q) ||
          r.phone.toLowerCase().contains(q) ||
          r.licenseNumber.toLowerCase().contains(q) ||
          r.vehicleNumber.toLowerCase().contains(q);

      if (!matchesSearch) return false;

      if (_dutyFilter == 'Online Only' && (!r.isOnline || r.status != 'active')) return false;
      if (_dutyFilter == 'Offline Only' && (r.isOnline && r.status == 'active')) return false;

      if (_vehicleFilter != 'All Types' && !r.vehicleType.contains(_vehicleFilter)) return false;

      return true;
    }).toList();

    if (filtered.isEmpty) {
      return const EmptyStateWidget(
        title: 'No Riders In This Queue',
        description: 'All rider partner applications have been processed.',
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
                  child: const Icon(Icons.two_wheeler, color: AppColors.primary, size: 24),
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
                          _buildDutyBadge(r),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text('Phone: ${r.phone} • Vehicle: ${r.vehicleType}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      const SizedBox(height: 4),
                      Text('Reg: ${r.vehicleNumber} • DL: ${r.licenseNumber}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                      if (r.rejectionReason != null) ...[
                        const SizedBox(height: 2),
                        Text('Reason: ${r.rejectionReason!}', style: const TextStyle(fontSize: 10, color: AppColors.nonVegRed, fontWeight: FontWeight.bold)),
                      ],
                    ],
                  ),
                ),

                // Telematics & Stats
                if (!isPendingQueue)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(CurrencyFormatter.formatMinor(r.totalEarningsMinor), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.vegGreen)),
                        const SizedBox(height: 2),
                        Text('⭐ ${r.rating} (${r.totalDeliveries} Trips)', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                        Text('🔋 ${r.batteryPercent}% • ${r.lastHeartbeat}', style: const TextStyle(fontSize: 9, color: Colors.grey)),
                      ],
                    ),
                  ),

                // Action Buttons
                if (isPendingQueue)
                  ElevatedButton.icon(
                    icon: const Icon(Icons.verified, size: 16, color: Colors.white),
                    label: const Text('REVIEW KYC', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.white)),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.vegGreen),
                    onPressed: () {
                      RiderKycModal.show(
                        context,
                        rider: r,
                        onApprove: (approved) {
                          setState(() {
                            final i = _riders.indexWhere((item) => item.uid == approved.uid);
                            if (i != -1) _riders[i] = approved;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Rider "${r.name}" approved & activated for food deliveries!')),
                          );
                        },
                        onReject: (rejected) {
                          setState(() {
                            final i = _riders.indexWhere((item) => item.uid == rejected.uid);
                            if (i != -1) _riders[i] = rejected;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Rider "${r.name}" KYC rejected. Feedback sent to courier.')),
                          );
                        },
                      );
                    },
                  )
                else
                  OutlinedButton(
                    onPressed: () {
                      RiderDetailModal.show(
                        context,
                        rider: r,
                        onUpdated: (updated) {
                          setState(() {
                            final i = _riders.indexWhere((item) => item.uid == updated.uid);
                            if (i != -1) _riders[i] = updated;
                          });
                        },
                      );
                    },
                    child: const Text('MANAGE FLEET & GPS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDutyBadge(AdminRiderModel r) {
    if (r.status == 'pendingKyc') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(color: Colors.amber.shade100, borderRadius: BorderRadius.circular(4)),
        child: const Text('PENDING KYC', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.brown)),
      );
    }

    if (r.status == 'suspended') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(color: AppColors.nonVegRed.withOpacity(0.12), borderRadius: BorderRadius.circular(4)),
        child: const Text('SUSPENDED', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.nonVegRed)),
      );
    }

    if (r.isBusy) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(color: Colors.purple.shade100, borderRadius: BorderRadius.circular(4)),
        child: const Text('ON ACTIVE TRIP', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.purple)),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: r.isOnline ? AppColors.vegGreen.withOpacity(0.12) : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        r.isOnline ? '🟢 ONLINE' : '🔴 OFFLINE',
        style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: r.isOnline ? AppColors.vegGreen : Colors.grey.shade700),
      ),
    );
  }
}
