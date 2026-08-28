import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'block_user_dialog.dart';

class AdminCustomerModel {
  final String uid;
  final String name;
  final String phone;
  final String email;
  final DateTime joinedDate;
  final int totalOrders;
  final int lifetimeSpendMinor;
  final String status; // 'active', 'suspended', 'deactivated'
  final String? defaultAddress;
  final String? suspensionReason;

  const AdminCustomerModel({
    required this.uid,
    required this.name,
    required this.phone,
    required this.email,
    required this.joinedDate,
    required this.totalOrders,
    required this.lifetimeSpendMinor,
    this.status = 'active',
    this.defaultAddress = 'Indiranagar 100ft Road, Bengaluru',
    this.suspensionReason,
  });
}

class UserDetailModal extends StatefulWidget {
  final AdminCustomerModel user;
  final Function(AdminCustomerModel updatedUser) onUserUpdated;
  final VoidCallback onUserDeleted;

  const UserDetailModal({
    super.key,
    required this.user,
    required this.onUserUpdated,
    required this.onUserDeleted,
  });

  static void show(
    BuildContext context, {
    required AdminCustomerModel user,
    required Function(AdminCustomerModel updatedUser) onUserUpdated,
    required VoidCallback onUserDeleted,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => UserDetailModal(
        user: user,
        onUserUpdated: onUserUpdated,
        onUserDeleted: onUserDeleted,
      ),
    );
  }

  @override
  State<UserDetailModal> createState() => _UserDetailModalState();
}

class _UserDetailModalState extends State<UserDetailModal> with SingleTickerProviderStateMixin {
  late AdminCustomerModel _user;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _user = widget.user;
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _handleBlockToggle() {
    final isBlocked = _user.status == 'suspended';

    BlockUserDialog.show(
      context,
      userName: _user.name,
      userPhone: _user.phone,
      isCurrentlyBlocked: isBlocked,
      onConfirm: (reason) {
        final updated = AdminCustomerModel(
          uid: _user.uid,
          name: _user.name,
          phone: _user.phone,
          email: _user.email,
          joinedDate: _user.joinedDate,
          totalOrders: _user.totalOrders,
          lifetimeSpendMinor: _user.lifetimeSpendMinor,
          status: isBlocked ? 'active' : 'suspended',
          defaultAddress: _user.defaultAddress,
          suspensionReason: isBlocked ? null : reason,
        );
        setState(() => _user = updated);
        widget.onUserUpdated(updated);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isBlocked
                ? 'Account for ${_user.name} has been unblocked.'
                : 'Account for ${_user.name} has been suspended.'),
          ),
        );
      },
    );
  }

  void _handleDeactivateToggle() {
    final isDeactivated = _user.status == 'deactivated';
    final updated = AdminCustomerModel(
      uid: _user.uid,
      name: _user.name,
      phone: _user.phone,
      email: _user.email,
      joinedDate: _user.joinedDate,
      totalOrders: _user.totalOrders,
      lifetimeSpendMinor: _user.lifetimeSpendMinor,
      status: isDeactivated ? 'active' : 'deactivated',
      defaultAddress: _user.defaultAddress,
      suspensionReason: isDeactivated ? null : 'Deactivated per user request',
    );
    setState(() => _user = updated);
    widget.onUserUpdated(updated);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(isDeactivated ? 'Account reactivated.' : 'Account deactivated.')),
    );
  }

  void _handleDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account (GDPR Compliance)', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text(
          'This action will permanently anonymize and delete the personal records for ${_user.name} (${_user.phone}). Order transaction ledger will be retained for tax compliance.',
          style: const TextStyle(fontSize: 12),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.nonVegRed),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
              widget.onUserDeleted();
            },
            child: const Text('PERMANENTLY DELETE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isSuspended = _user.status == 'suspended';
    final bool isDeactivated = _user.status == 'deactivated';

    return Material(
      color: Colors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.85,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.primaryLight,
                      child: Text(
                        _user.name.isNotEmpty ? _user.name[0].toUpperCase() : 'U',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(_user.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(width: 8),
                            _buildStatusBadge(_user.status),
                          ],
                        ),
                        Text('${_user.phone} • ${_user.email}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ],
                ),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const Divider(height: 20),

            // Key Metrics Pill
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem('Lifetime Spend (LTV)', CurrencyFormatter.formatMinor(_user.lifetimeSpendMinor), AppColors.primary),
                  _buildStatItem('Total Orders', '${_user.totalOrders} Orders', AppColors.textPrimary),
                  _buildStatItem('Avg Basket', CurrencyFormatter.formatMinor((_user.lifetimeSpendMinor / (_user.totalOrders > 0 ? _user.totalOrders : 1)).round()), Colors.blue.shade700),
                  _buildStatItem('Joined Date', '${_user.joinedDate.day}/${_user.joinedDate.month}/${_user.joinedDate.year}', AppColors.textSecondary),
                ],
              ),
            ),
            const SizedBox(height: 12),

            if (isSuspended && _user.suspensionReason != null)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.nonVegRed.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.nonVegRed.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning, color: AppColors.nonVegRed, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Suspension Reason: ${_user.suspensionReason!}',
                        style: const TextStyle(fontSize: 11, color: AppColors.nonVegRed, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),

            // Tab Bar
            TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              tabs: [
                Tab(text: 'Order History (${_user.totalOrders})'),
                const Tab(text: 'Support Tickets (2)'),
                const Tab(text: 'Saved Addresses'),
              ],
            ),
            const SizedBox(height: 10),

            // Tab Views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Tab 0: Order History
                  ListView(
                    children: [
                      _buildOrderHistoryTile('ORD_4891', 'Spice Junction Biryani', '2x Chicken Dum Biryani', 71200, 'Delivered', DateTime.now().subtract(const Duration(hours: 3))),
                      _buildOrderHistoryTile('ORD_4820', 'Punjab Grill', '1x Paneer Butter Masala, 3x Naan', 48500, 'Delivered', DateTime.now().subtract(const Duration(days: 2))),
                      _buildOrderHistoryTile('ORD_4710', 'Burger King Express', '2x Whopper Combo', 39000, 'Delivered', DateTime.now().subtract(const Duration(days: 5))),
                      _buildOrderHistoryTile('ORD_4602', 'Chai Point', '1x Ginger Chai Flask, 2x Samosa', 24000, 'Cancelled', DateTime.now().subtract(const Duration(days: 9))),
                    ],
                  ),

                  // Tab 1: Support Tickets
                  ListView(
                    children: [
                      _buildSupportTicketTile('TCK_8912', 'Missing Drink Item in Order #ORD_4891', 'Customer reported missing Thums Up can. Instant ₹85 refund issued to wallet.', 'RESOLVED', AppColors.vegGreen),
                      _buildSupportTicketTile('TCK_8740', 'Delayed Delivery inquiry for #ORD_4710', 'Rider stuck in heavy rain traffic near Koramangala. ETA updated to customer.', 'CLOSED', Colors.grey.shade700),
                    ],
                  ),

                  // Tab 2: Saved Addresses
                  ListView(
                    children: [
                      _buildAddressTile('Home (Default)', 'Indiranagar 100ft Road, Flat 402, Bengaluru 560038'),
                      _buildAddressTile('Office / Work', 'WeWork Galaxy, Residency Road, Bengaluru 560025'),
                      _buildAddressTile('Parents House', 'HSR Layout Sector 2, 14th Main, Bengaluru 560102'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Footer Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: Icon(isSuspended ? Icons.lock_open : Icons.block, size: 16, color: isSuspended ? AppColors.vegGreen : AppColors.nonVegRed),
                    label: Text(isSuspended ? 'UNBLOCK ACCOUNT' : 'BLOCK / SUSPEND', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: isSuspended ? AppColors.vegGreen : AppColors.nonVegRed)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: BorderSide(color: isSuspended ? AppColors.vegGreen : AppColors.nonVegRed),
                    ),
                    onPressed: _handleBlockToggle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.pause_circle_outline, size: 16),
                    label: Text(isDeactivated ? 'REACTIVATE' : 'DEACTIVATE', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: _handleDeactivateToggle,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Delete Account (GDPR Compliance)',
                  icon: const Icon(Icons.delete_outline, color: AppColors.nonVegRed),
                  onPressed: _handleDelete,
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

  Widget _buildOrderHistoryTile(String orderId, String restaurant, String items, int amountMinor, String status, DateTime date) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(restaurant, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  Text('#$orderId • $items', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary), overflow: TextOverflow.ellipsis),
                  Text('${date.day}/${date.month}/${date.year}', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(CurrencyFormatter.formatMinor(amountMinor), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 2),
                Text(
                  status.toUpperCase(),
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: status == 'Delivered' ? AppColors.vegGreen : AppColors.nonVegRed),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportTicketTile(String ticketId, String subject, String resolution, String status, Color statusColor) {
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
                Text('#$ticketId', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, fontFamily: 'monospace')),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                  child: Text(status, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: statusColor)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(subject, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 2),
            Text(resolution, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressTile(String label, String address) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        leading: const Icon(Icons.location_on, color: AppColors.primary, size: 20),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        subtitle: Text(address, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ),
    );
  }
}
