import 'dart:async';
import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';
import 'auth/terms_privacy_dialog.dart';

class ProfileScreen extends StatefulWidget {
  final UserModel user;
  final AuthRepository authRepo;
  final VoidCallback onOpenWallet;
  final VoidCallback onOpenSupport;
  final Function(OrderModel) onReorder;
  final Function(OrderModel)? onTrackOrder;
  final VoidCallback onLogout;
  final OrderModel? lastOrder;

  const ProfileScreen({
    super.key,
    required this.user,
    required this.authRepo,
    required this.onOpenWallet,
    required this.onOpenSupport,
    required this.onReorder,
    this.onTrackOrder,
    required this.onLogout,
    this.lastOrder,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final OrderRepository _orderRepo = FirestoreOrderRepository();
  StreamSubscription<List<OrderModel>>? _orderSub;
  List<OrderModel> _allOrders = [];
  late UserModel _currentUser;

  // Mock settings state
  bool _pushOrderUpdates = true;
  bool _whatsappUpdates = true;
  bool _promoOffers = false;

  final List<AddressModel> _savedAddresses = [
    const AddressModel(
      id: 'addr_1',
      userId: 'user_demo',
      label: 'Home',
      lat: 12.9716,
      lng: 77.5946,
      formattedAddress: 'Flat 402, Green Glen Layout, Bellandur, Bengaluru - 560103',
    ),
    const AddressModel(
      id: 'addr_2',
      userId: 'user_demo',
      label: 'Work / Office',
      lat: 12.9352,
      lng: 77.6245,
      formattedAddress: 'RMZ Ecospace, 5th Floor, Outer Ring Road, Bengaluru - 560103',
    ),
  ];

  final List<Map<String, dynamic>> _favoriteRestaurants = [
    {
      'name': 'Spice Junction Biryani & Curry',
      'cuisine': 'Biryani, North Indian',
      'rating': 4.6,
      'address': 'Indiranagar, Bengaluru',
    },
    {
      'name': 'Pizza Roma Artisanal Oven',
      'cuisine': 'Italian, Wood-fired Pizza',
      'rating': 4.7,
      'address': 'Koramangala, Bengaluru',
    },
  ];

  final List<Map<String, String>> _supportTickets = [
    {
      'id': 'TKT_9921',
      'subject': 'Order Delayed - Instant ₹50 Wallet Compensation',
      'date': 'Yesterday, 8:30 PM',
      'status': 'RESOLVED',
    },
    {
      'id': 'TKT_8814',
      'subject': 'Extra Cheese item refunded',
      'date': '18 Aug 2026',
      'status': 'RESOLVED',
    },
  ];

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
    _orderSub = _orderRepo.streamAllOrders().listen((orders) {
      if (mounted) {
        setState(() {
          _allOrders = orders;
        });
      }
    });
  }

  @override
  void dispose() {
    _orderSub?.cancel();
    super.dispose();
  }

  List<OrderModel> get _activeOrders =>
      _allOrders.where((o) => o.status != OrderStatus.delivered && o.status != OrderStatus.cancelled).toList();

  List<OrderModel> get _pastOrders {
    final past = _allOrders.where((o) => o.status == OrderStatus.delivered || o.status == OrderStatus.cancelled).toList();
    if (past.isEmpty && widget.lastOrder != null) {
      return [widget.lastOrder!];
    }
    return past;
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Out?'),
        content: const Text('Are you sure you want to log out of your PriBite account?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.nonVegRed),
            onPressed: () async {
              Navigator.pop(ctx);
              await widget.authRepo.signOut();
              widget.onLogout();
            },
            child: const Text('LOG OUT', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showAccountDeletionDialog() {
    String selectedReason = 'No longer using the app';
    final List<String> reasons = [
      'No longer using the app',
      'Privacy concerns',
      'Too many notifications',
      'Moving to another area',
      'Other reason',
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Delete Account Request'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'This action will permanently disable your account and purge active login sessions according to DPDP Act data protection guidelines.',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                const Text('Please tell us why you are leaving:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: selectedReason,
                  isExpanded: true,
                  items: reasons.map((r) => DropdownMenuItem(value: r, child: Text(r, style: const TextStyle(fontSize: 12)))).toList(),
                  onChanged: (val) => setDialogState(() => selectedReason = val!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.nonVegRed),
              onPressed: () async {
                Navigator.pop(ctx);
                await widget.authRepo.deleteAccount(widget.user.uid, reason: selectedReason);
                widget.onLogout();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Account deleted & session purged successfully.')),
                );
              },
              child: const Text('CONFIRM DELETE', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditProfileModal() {
    final nameController = TextEditingController(text: _currentUser.name);
    final emailController = TextEditingController(text: _currentUser.email ?? '');
    String selectedAvatar = _currentUser.profilePhotoUrl ?? '🍔';
    final List<String> avatars = ['🍔', '🍕', '🥗', '🍣', '🌮', '🍩'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            top: 20,
            left: 20,
            right: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Edit Profile & Foodie Avatar', style: AppTypography.titleMedium),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                ],
              ),
              const Divider(),
              const SizedBox(height: 8),

              const Text('Choose Your Foodie Avatar:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: avatars.map((av) {
                  final isSelected = selectedAvatar == av;
                  return GestureDetector(
                    onTap: () => setModalState(() => selectedAvatar = av),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primaryLight : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(color: isSelected ? AppColors.primary : Colors.grey.shade300, width: 2),
                      ),
                      child: Text(av, style: const TextStyle(fontSize: 24)),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person_outline)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email Address', prefixIcon: Icon(Icons.email_outlined)),
              ),
              const SizedBox(height: 20),

              AppButton(
                text: 'SAVE PROFILE CHANGES',
                onPressed: () async {
                  final newName = nameController.text.trim();
                  final newEmail = emailController.text.trim();
                  if (newName.isEmpty) return;

                  final updated = UserModel(
                    uid: _currentUser.uid,
                    phone: _currentUser.phone,
                    name: newName,
                    email: newEmail.isNotEmpty ? newEmail : null,
                    profilePhotoUrl: selectedAvatar,
                    role: _currentUser.role,
                    createdAt: _currentUser.createdAt,
                  );

                  await widget.authRepo.updateProfile(updated);
                  setState(() => _currentUser = updated);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile updated successfully!')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSavedAddressesModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Saved Delivery Addresses', style: AppTypography.titleMedium),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                ],
              ),
              const Divider(),
              const SizedBox(height: 8),
              ..._savedAddresses.map((addr) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.location_on, color: AppColors.primary, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(addr.label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              const SizedBox(height: 2),
                              Text(addr.formattedAddress, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppColors.nonVegRed, size: 18),
                          onPressed: () {
                            setModalState(() => _savedAddresses.remove(addr));
                            setState(() {});
                          },
                        ),
                      ],
                    ),
                  )),
              const SizedBox(height: 12),
              AppButton(
                text: '+ ADD NEW ADDRESS',
                onPressed: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Add address dialog opened.')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFavoritesModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Favourite Restaurants ❤️', style: AppTypography.titleMedium),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            ..._favoriteRestaurants.map((fav) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.primaryLight,
                    child: Icon(Icons.restaurant, color: AppColors.primary),
                  ),
                  title: Text(fav['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  subtitle: Text('${fav["cuisine"]} • ⭐ ${fav["rating"]}\n${fav["address"]}',
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Opening ${fav["name"]} menu...')),
                    );
                  },
                )),
          ],
        ),
      ),
    );
  }

  void _showNotificationSettingsModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Notification Preferences', style: AppTypography.titleMedium),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                ],
              ),
              const Divider(),
              const SizedBox(height: 8),

              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.primary,
                title: const Text('Live Order Status (SMS & Push)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                subtitle: const Text('Get live alerts when your food is preparing, picked up and arriving',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                value: _pushOrderUpdates,
                onChanged: (val) {
                  setModalState(() => _pushOrderUpdates = val);
                  setState(() {});
                },
              ),
              const Divider(height: 12),

              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.primary,
                title: const Text('WhatsApp Order Notifications', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                subtitle: const Text('Receive receipt PDFs and live delivery updates on WhatsApp',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                value: _whatsappUpdates,
                onChanged: (val) {
                  setModalState(() => _whatsappUpdates = val);
                  setState(() {});
                },
              ),
              const Divider(height: 12),

              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.primary,
                title: const Text('Promotions, Discounts & Deals', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                subtitle: const Text('Special festive offers and personalized coupon recommendations',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                value: _promoOffers,
                onChanged: (val) {
                  setModalState(() => _promoOffers = val);
                  setState(() {});
                },
              ),
              const SizedBox(height: 16),

              AppButton(
                text: 'SAVE PREFERENCES',
                onPressed: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Notification settings updated successfully!')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSupportTicketsModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Support Tickets & Help Desk', style: AppTypography.titleMedium),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),

            ..._supportTickets.map((tkt) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.confirmation_number_outlined, color: AppColors.primary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${tkt["id"]} • ${tkt["subject"]}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                            const SizedBox(height: 2),
                            Text('${tkt["date"]} • ${tkt["status"]}',
                                style: const TextStyle(fontSize: 10, color: AppColors.vegGreen, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
            const SizedBox(height: 12),

            AppButton(
              text: 'START NEW 24x7 LIVE CHAT',
              onPressed: () {
                Navigator.pop(ctx);
                widget.onOpenSupport();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showRateOrderDialog(OrderModel order) {
    double restRating = 5.0;
    double riderRating = 5.0;
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Rate order from ${order.restaurantName}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Food Quality & Taste (Restaurant)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                Row(
                  children: List.generate(5, (index) {
                    final star = index + 1;
                    return IconButton(
                      icon: Icon(star <= restRating ? Icons.star : Icons.star_border, color: AppColors.ratingGold),
                      onPressed: () => setDialogState(() => restRating = star.toDouble()),
                    );
                  }),
                ),
                const SizedBox(height: 10),
                const Text('Delivery Experience (Partner)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                Row(
                  children: List.generate(5, (index) {
                    final star = index + 1;
                    return IconButton(
                      icon: Icon(star <= riderRating ? Icons.star : Icons.star_border, color: AppColors.ratingGold),
                      onPressed: () => setDialogState(() => riderRating = star.toDouble()),
                    );
                  }),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: commentController,
                  decoration: const InputDecoration(
                    hintText: 'Share feedback (e.g. delicious biryani, prompt rider)',
                    hintStyle: TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('🎉 Thank you! Rating & review submitted successfully.')),
                );
              },
              child: const Text('SUBMIT REVIEW', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showOrderInvoiceDialog(OrderModel order) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Tax Invoice & Receipt', style: AppTypography.titleMedium),
            IconButton(icon: const Icon(Icons.close, size: 20), onPressed: () => Navigator.pop(ctx)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Order ID: #${order.id}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              Text('Date: ${order.createdAt.toLocal().toString().split('.')[0]}', style: const TextStyle(fontSize: 11)),
              const Divider(height: 16),
              Text('RESTAURANT: ${order.restaurantName}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.primary)),
              const Text('FSSAI Lic: 11223344556677 • GSTIN: 29AAAAA0000A1Z5', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
              const Divider(height: 16),
              ...order.items.map((i) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${i.quantity}x ${i.item.name}', style: const TextStyle(fontSize: 11)),
                        Text(CurrencyFormatter.formatMinor(i.itemTotalMinor), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                      ],
                    ),
                  )),
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('GRAND TOTAL PAID', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  Text(CurrencyFormatter.formatMinor(order.grandTotalMinor),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary)),
                ],
              ),
            ],
          ),
        ),
        actions: [
          AppButton(
            text: 'DOWNLOAD INVOICE PDF',
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Tax invoice downloaded to device.')),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final initials = _currentUser.name.isNotEmpty
        ? _currentUser.name.trim().split(' ').map((n) => n.isNotEmpty ? n[0] : '').take(2).join().toUpperCase()
        : 'FE';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('My Account & Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
            tooltip: 'Edit Profile',
            onPressed: _showEditProfileModal,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. User Profile Card
          Card(
            color: AppColors.primaryLight,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.primary,
                    child: _currentUser.profilePhotoUrl != null && _currentUser.profilePhotoUrl!.length <= 4
                        ? Text(_currentUser.profilePhotoUrl!, style: const TextStyle(fontSize: 28))
                        : Text(initials, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(_currentUser.name.isNotEmpty ? _currentUser.name : 'Foodie Explorer',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            GestureDetector(
                              onTap: _showEditProfileModal,
                              child: const Text('Edit',
                                  style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12)),
                            ),
                          ],
                        ),
                        Text(
                          '${_currentUser.phone}${_currentUser.email != null && _currentUser.email!.isNotEmpty ? " • ${_currentUser.email}" : ""}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(4)),
                          child: const Text('PRIBITE GOLD MEMBER',
                              style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 2. Active Orders (if any)
          if (_activeOrders.isNotEmpty) ...[
            const Text('ACTIVE ORDERS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            ..._activeOrders.map((ord) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(ord.restaurantName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: AppColors.vegGreen.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                              child: Text(ord.status.name.toUpperCase(),
                                  style: const TextStyle(color: AppColors.vegGreen, fontWeight: FontWeight.bold, fontSize: 10)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('${ord.items.length} items • ${CurrencyFormatter.formatMinor(ord.grandTotalMinor)}',
                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        const SizedBox(height: 10),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            minimumSize: const Size(double.infinity, 36),
                          ),
                          icon: const Icon(Icons.navigation_outlined, size: 14, color: Colors.white),
                          label: const Text('LIVE GPS TRACKING ➔', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                          onPressed: () {
                            if (widget.onTrackOrder != null) {
                              widget.onTrackOrder!(ord);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                )),
            const SizedBox(height: 12),
          ],

          // 3. Past Orders History
          const Text('PAST ORDERS & REORDER', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          if (_pastOrders.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: Text('No previous orders found.', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                ),
              ),
            )
          else
            ..._pastOrders.map((ord) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(ord.restaurantName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            Text(CurrencyFormatter.formatMinor(ord.grandTotalMinor),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${ord.items.map((i) => "${i.quantity}x ${i.item.name}").join(", ")}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                        const Divider(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 6),
                                  side: BorderSide(color: Colors.grey.shade300),
                                ),
                                onPressed: () => _showOrderInvoiceDialog(ord),
                                child: const Text('RECEIPT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 6),
                                  side: const BorderSide(color: AppColors.ratingGold),
                                ),
                                onPressed: () => _showRateOrderDialog(ord),
                                child: const Text('RATE ⭐', style: TextStyle(color: AppColors.ratingGold, fontSize: 11, fontWeight: FontWeight.bold)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  padding: const EdgeInsets.symmetric(vertical: 6),
                                ),
                                onPressed: () => widget.onReorder(ord),
                                child: const Text('REORDER', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )),
          const SizedBox(height: 16),

          // 4. Quick Account Actions (Addresses, Favorites, Wallet, Notifications)
          const Text('ACCOUNT SETTINGS & PREFERENCES', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.location_on_outlined, color: AppColors.primary),
                  title: const Text('Saved Delivery Addresses', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  subtitle: Text('${_savedAddresses.length} addresses saved', style: const TextStyle(fontSize: 11)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _showSavedAddressesModal,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.favorite_border, color: AppColors.primary),
                  title: const Text('Favourite Restaurants', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  subtitle: Text('${_favoriteRestaurants.length} saved dining spots', style: const TextStyle(fontSize: 11)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _showFavoritesModal,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.account_balance_wallet_outlined, color: AppColors.primary),
                  title: const Text('PriBite In-App Wallet & Cash', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  subtitle: const Text('Instant refunds & 1-tap fast checkout', style: TextStyle(fontSize: 11)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: widget.onOpenWallet,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.notifications_outlined, color: AppColors.primary),
                  title: const Text('Notification Preferences', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  subtitle: const Text('SMS, WhatsApp & Push notification toggles', style: TextStyle(fontSize: 11)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _showNotificationSettingsModal,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 5. Help, Support & Legal
          const Text('HELP, LEGAL & PRIVACY', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.support_agent_outlined, color: AppColors.primary),
                  title: const Text('24x7 Customer Support Desk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  subtitle: const Text('Support tickets, refunds & live agent chat', style: TextStyle(fontSize: 11)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _showSupportTicketsModal,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.description_outlined, color: AppColors.primary),
                  title: const Text('Terms of Service', style: TextStyle(fontSize: 13)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => TermsPrivacyDialog.show(context, onAccept: () {}),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined, color: AppColors.primary),
                  title: const Text('Privacy Policy (DPDP Act Compliance)', style: TextStyle(fontSize: 13)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => TermsPrivacyDialog.show(context, onAccept: () {}),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // 6. Logout & Account Deletion
          OutlinedButton.icon(
            icon: const Icon(Icons.logout, color: AppColors.nonVegRed, size: 18),
            label: const Text('LOG OUT OF ACCOUNT', style: TextStyle(color: AppColors.nonVegRed, fontWeight: FontWeight.bold, fontSize: 12)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.nonVegRed),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: _confirmLogout,
          ),
          const SizedBox(height: 10),

          Center(
            child: TextButton.icon(
              icon: const Icon(Icons.delete_forever_outlined, size: 16, color: Colors.grey),
              label: const Text(
                'Request Account Deletion (DPDP Act Compliance)',
                style: TextStyle(color: Colors.grey, fontSize: 11),
              ),
              onPressed: _showAccountDeletionDialog,
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
