import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'user_detail_modal.dart';
import 'block_user_dialog.dart';

class UsersManagementScreen extends StatefulWidget {
  const UsersManagementScreen({super.key});

  @override
  State<UsersManagementScreen> createState() => _UsersManagementScreenState();
}

class _UsersManagementScreenState extends State<UsersManagementScreen> {
  String _searchQuery = '';
  String _statusFilter = 'All Status';
  String _sortBy = 'Newest Joined';

  final List<AdminCustomerModel> _customers = [
    AdminCustomerModel(
      uid: 'user_demo',
      name: 'Utkarsh Anand',
      phone: '+919876543210',
      email: 'utkarsh@example.com',
      joinedDate: DateTime(2026, 1, 14),
      totalOrders: 28,
      lifetimeSpendMinor: 1485000, // ₹14,850.00
      status: 'active',
      defaultAddress: 'Indiranagar 100ft Road, Bengaluru',
    ),
    AdminCustomerModel(
      uid: 'user_cust_02',
      name: 'Priya Sharma',
      phone: '+919876543211',
      email: 'priya.sharma@example.com',
      joinedDate: DateTime(2026, 2, 2),
      totalOrders: 16,
      lifetimeSpendMinor: 892000, // ₹8,920.00
      status: 'active',
      defaultAddress: 'Koramangala 5th Block, Bengaluru',
    ),
    AdminCustomerModel(
      uid: 'user_cust_03',
      name: 'Aakash Verma',
      phone: '+919876543299',
      email: 'aakash.v@example.com',
      joinedDate: DateTime(2026, 1, 28),
      totalOrders: 4,
      lifetimeSpendMinor: 182000, // ₹1,820.00
      status: 'suspended',
      suspensionReason: 'Abusive behavior towards delivery partner (#TCK_8740)',
      defaultAddress: 'HSR Layout Sector 1, Bengaluru',
    ),
    AdminCustomerModel(
      uid: 'user_cust_04',
      name: 'Sneha Patel',
      phone: '+919876543214',
      email: 'sneha.p@example.com',
      joinedDate: DateTime(2026, 2, 10),
      totalOrders: 9,
      lifetimeSpendMinor: 420000, // ₹4,200.00
      status: 'active',
      defaultAddress: 'Bandra West, Mumbai',
    ),
    AdminCustomerModel(
      uid: 'user_cust_05',
      name: 'Rahul Deshmukh',
      phone: '+919876543215',
      email: 'rahul.d@example.com',
      joinedDate: DateTime(2025, 12, 1),
      totalOrders: 2,
      lifetimeSpendMinor: 95000, // ₹950.00
      status: 'deactivated',
      suspensionReason: 'User self-requested deactivation',
      defaultAddress: 'CyberHub, Gurgaon',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // Filter and Sort Customers
    List<AdminCustomerModel> filtered = _customers.where((c) {
      final q = _searchQuery.toLowerCase();
      final matchesSearch = c.name.toLowerCase().contains(q) ||
          c.phone.toLowerCase().contains(q) ||
          c.email.toLowerCase().contains(q) ||
          c.uid.toLowerCase().contains(q);

      if (!matchesSearch) return false;

      if (_statusFilter == 'Active' && c.status != 'active') return false;
      if (_statusFilter == 'Suspended' && c.status != 'suspended') return false;
      if (_statusFilter == 'Deactivated' && c.status != 'deactivated') return false;

      return true;
    }).toList();

    if (_sortBy == 'Highest Spend') {
      filtered.sort((a, b) => b.lifetimeSpendMinor.compareTo(a.lifetimeSpendMinor));
    } else if (_sortBy == 'Most Orders') {
      filtered.sort((a, b) => b.totalOrders.compareTo(a.totalOrders));
    } else {
      filtered.sort((a, b) => b.joinedDate.compareTo(a.joinedDate));
    }

    final int activeCount = _customers.where((c) => c.status == 'active').length;
    final int suspendedCount = _customers.where((c) => c.status == 'suspended').length;
    final int deactivatedCount = _customers.where((c) => c.status == 'deactivated').length;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Header Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('CUSTOMER & USER DIRECTORY', style: AppTypography.displayLarge),
                const SizedBox(height: 2),
                Text(
                  '${_customers.length} Total Registered Customers • $activeCount Active • $suspendedCount Suspended • $deactivatedCount Deactivated',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Search & Filter Toolbar Card
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.grey.shade200),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxWidth < 750;

                final searchField = TextField(
                  decoration: InputDecoration(
                    hintText: 'Search by Customer Name, Phone (+91), Email, or UID...',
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
                      value: _statusFilter,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      items: ['All Status', 'Active', 'Suspended', 'Deactivated']
                          .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _statusFilter = val);
                      },
                    ),
                    const SizedBox(width: 12),
                    DropdownButton<String>(
                      value: _sortBy,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      items: ['Newest Joined', 'Highest Spend', 'Most Orders']
                          .map((s) => DropdownMenuItem(value: s, child: Text('Sort: $s')))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _sortBy = val);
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

        // Customer Cards / Table List
        if (filtered.isEmpty)
          const EmptyStateWidget(
            title: 'No Customers Found',
            description: 'Try adjusting your search query or status filters.',
          )
        else
          ...filtered.map((user) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: AppColors.primaryLight,
                        child: Text(
                          user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Customer Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                const SizedBox(width: 8),
                                _buildStatusBadge(user.status),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${user.phone} • ${user.email}',
                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            ),
                            if (user.status == 'suspended' && user.suspensionReason != null)
                              Text(
                                'Reason: ${user.suspensionReason!}',
                                style: const TextStyle(fontSize: 10, color: AppColors.nonVegRed, fontWeight: FontWeight.bold),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),

                      // LTV Metrics
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              CurrencyFormatter.formatMinor(user.lifetimeSpendMinor),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary),
                            ),
                            Text(
                              '${user.totalOrders} Orders',
                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),

                      // Action Buttons
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              visualDensity: VisualDensity.compact,
                            ),
                            onPressed: () {
                              UserDetailModal.show(
                                context,
                                user: user,
                                onUserUpdated: (updated) {
                                  setState(() {
                                    final idx = _customers.indexWhere((c) => c.uid == updated.uid);
                                    if (idx != -1) _customers[idx] = updated;
                                  });
                                },
                                onUserDeleted: () {
                                  setState(() => _customers.removeWhere((c) => c.uid == user.uid));
                                },
                              );
                            },
                            child: const Text('VIEW PROFILE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: Icon(
                              user.status == 'suspended' ? Icons.lock_open : Icons.block,
                              size: 18,
                              color: user.status == 'suspended' ? AppColors.vegGreen : AppColors.nonVegRed,
                            ),
                            tooltip: user.status == 'suspended' ? 'Unblock User' : 'Block User',
                            onPressed: () {
                              final isBlocked = user.status == 'suspended';
                              BlockUserDialog.show(
                                context,
                                userName: user.name,
                                userPhone: user.phone,
                                isCurrentlyBlocked: isBlocked,
                                onConfirm: (reason) {
                                  setState(() {
                                    final idx = _customers.indexWhere((c) => c.uid == user.uid);
                                    if (idx != -1) {
                                      _customers[idx] = AdminCustomerModel(
                                        uid: user.uid,
                                        name: user.name,
                                        phone: user.phone,
                                        email: user.email,
                                        joinedDate: user.joinedDate,
                                        totalOrders: user.totalOrders,
                                        lifetimeSpendMinor: user.lifetimeSpendMinor,
                                        status: isBlocked ? 'active' : 'suspended',
                                        defaultAddress: user.defaultAddress,
                                        suspensionReason: isBlocked ? null : reason,
                                      );
                                    }
                                  });
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg = AppColors.vegGreen.withOpacity(0.12);
    Color fg = AppColors.vegGreen;
    String text = 'ACTIVE';

    if (status == 'suspended') {
      bg = AppColors.nonVegRed.withOpacity(0.12);
      fg = AppColors.nonVegRed;
      text = 'SUSPENDED';
    } else if (status == 'deactivated') {
      bg = Colors.grey.shade200;
      fg = Colors.grey.shade700;
      text = 'DEACTIVATED';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(4)),
      child: Text(text, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: fg)),
    );
  }
}
