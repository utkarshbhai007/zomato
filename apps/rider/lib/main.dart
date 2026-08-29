import 'dart:async';
import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';

import 'screens/auth/rider_login_screen.dart';
import 'screens/onboarding/rider_onboarding_wizard.dart';
import 'screens/onboarding/rider_status_screen.dart';
import 'screens/duty/duty_toggle_bar.dart';
import 'screens/duty/availability_settings_screen.dart';
import 'screens/jobs/incoming_job_alert_dialog.dart';
import 'screens/jobs/active_delivery_screen.dart';
import 'screens/earnings/rider_earnings_screen.dart';

void main() {
  runApp(const RiderApp());
}

class RiderApp extends StatefulWidget {
  final AuthRepository? authRepo;
  final RiderRepository? riderRepo;
  final OrderRepository? orderRepo;

  const RiderApp({
    super.key,
    this.authRepo,
    this.riderRepo,
    this.orderRepo,
  });

  @override
  State<RiderApp> createState() => _RiderAppState();
}

class _RiderAppState extends State<RiderApp> {
  late final AuthRepository _authRepo;
  late final RiderRepository _riderRepo;
  late final OrderRepository _orderRepo;

  UserModel? _currentUser;
  RiderModel? _riderModel;
  bool _isEditingKyc = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _authRepo = widget.authRepo ?? FirestoreAuthRepository();
    _riderRepo = widget.riderRepo ?? FirestoreRiderRepository();
    _orderRepo = widget.orderRepo ?? FirestoreOrderRepository();
    _checkInitialAuth();
  }

  Future<void> _checkInitialAuth() async {
    final userRes = await _authRepo.restoreSession();
    if (userRes.isSuccess && userRes.successOrNull != null) {
      final user = userRes.successOrNull!;
      if (user.role == UserRole.rider) {
        _currentUser = user;
        final riderRes = await _riderRepo.getRiderProfile(user.uid);
        if (riderRes.isSuccess) {
          _riderModel = riderRes.successOrNull;
        }
      }
    }
    setState(() => _isLoading = false);
  }

  void _onAuthSuccess(UserModel user) async {
    setState(() {
      _currentUser = user;
      _isLoading = true;
    });

    final riderRes = await _riderRepo.getRiderProfile(user.uid);
    setState(() {
      _riderModel = riderRes.successOrNull;
      _isLoading = false;
    });
  }

  void _onKycSubmitted(RiderModel submittedRider) {
    setState(() {
      _riderModel = submittedRider;
      _isEditingKyc = false;
    });
  }

  void _onLogout() async {
    await _authRepo.signOut();
    setState(() {
      _currentUser = null;
      _riderModel = null;
      _isEditingKyc = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PriBite Delivery Partner',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: _isLoading
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : _buildCurrentScreen(),
    );
  }

  Widget _buildCurrentScreen() {
    if (_currentUser == null) {
      return RiderLoginScreen(
        authRepo: _authRepo,
        onAuthSuccess: _onAuthSuccess,
      );
    }

    if (_riderModel == null || _isEditingKyc) {
      return RiderOnboardingWizard(
        user: _currentUser!,
        riderRepo: _riderRepo,
        initialRiderData: _riderModel,
        onSubmitted: _onKycSubmitted,
      );
    }

    if (_riderModel!.status != RiderStatus.approved) {
      return RiderStatusScreen(
        rider: _riderModel!,
        riderRepo: _riderRepo,
        onApprovedProceed: () {
          setState(() {
            _riderModel = RiderModel(
              uid: _riderModel!.uid,
              name: _riderModel!.name,
              phone: _riderModel!.phone,
              vehicleType: _riderModel!.vehicleType,
              vehicleNumber: _riderModel!.vehicleNumber,
              vehicleModel: _riderModel!.vehicleModel,
              licenseNumber: _riderModel!.licenseNumber,
              status: RiderStatus.approved,
              isOnline: true,
              currentLat: _riderModel!.currentLat,
              currentLng: _riderModel!.currentLng,
              rating: 5.0,
              totalDeliveries: 0,
            );
          });
        },
        onResubmit: () {
          setState(() => _isEditingKyc = true);
        },
        onLogout: _onLogout,
      );
    }

    return RiderDashboardScreen(
      rider: _riderModel,
      orderRepo: _orderRepo,
      riderRepo: _riderRepo,
      onLogout: _onLogout,
    );
  }
}

class RiderDashboardScreen extends StatefulWidget {
  final RiderModel? rider;
  final OrderRepository? orderRepo;
  final RiderRepository? riderRepo;
  final VoidCallback? onLogout;

  const RiderDashboardScreen({
    super.key,
    this.rider,
    this.orderRepo,
    this.riderRepo,
    this.onLogout,
  });

  @override
  State<RiderDashboardScreen> createState() => _RiderDashboardScreenState();
}

class _RiderDashboardScreenState extends State<RiderDashboardScreen> {
  bool _isOnline = true;
  int _currentTab = 0;
  late final OrderRepository _orderRepo;
  StreamSubscription<List<OrderModel>>? _orderSub;
  List<OrderModel> _jobs = [];

  @override
  void initState() {
    super.initState();
    _orderRepo = widget.orderRepo ?? FirestoreOrderRepository();
    _loadJobs();
    _orderSub = _orderRepo.streamAllOrders().listen((allOrders) {
      if (mounted) {
        setState(() {
          _jobs = allOrders.where((o) =>
              o.status == OrderStatus.readyForPickup ||
              o.status == OrderStatus.pickedUp ||
              o.status == OrderStatus.onTheWay ||
              o.status == OrderStatus.delivered).toList();
        });
      }
    });
  }

  @override
  void dispose() {
    _orderSub?.cancel();
    super.dispose();
  }

  Future<void> _loadJobs() async {
    final res = await _orderRepo.getRiderJobs(widget.rider?.uid ?? 'rider_1');
    if (res.isSuccess) {
      setState(() => _jobs = res.successOrNull!);
    }
  }

  void _advanceJobStep(String orderId, OrderStatus nextStatus, {bool isCod = false, int grandTotalMinor = 0}) async {
    if (nextStatus == OrderStatus.delivered && isCod) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Collect Cash On Delivery'),
          content: Text('Please collect ${CurrencyFormatter.formatMinor(grandTotalMinor)} cash from customer before handing over the food.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('CANCEL')),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('CASH COLLECTED & COMPLETE'),
            ),
          ],
        ),
      );

      if (confirmed != true) return;
    }

    final res = await _orderRepo.updateOrderStatus(orderId: orderId, newStatus: nextStatus);
    if (res.isSuccess) {
      _loadJobs();
    }
  }

  @override
  Widget build(BuildContext context) {
    final deliveredCount = _jobs.where((j) => j.status == OrderStatus.delivered).length;
    final totalEarnings = deliveredCount * 32.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.rider?.name ?? 'Rider Delivery Partner'),
        actions: [
          IconButton(
            icon: const Badge(
              label: Text('1'),
              backgroundColor: AppColors.primary,
              child: Icon(Icons.notifications_outlined),
            ),
            tooltip: 'Notifications',
            onPressed: () async {
              final notifRepo = MockNotificationRepository();
              final res = await notifRepo.getUserNotifications(widget.rider?.uid ?? 'rider_01');
              if (context.mounted && res.isSuccess) {
                NotificationCenterSheet.show(
                  context,
                  notifications: res.successOrNull!,
                  onMarkAsRead: (id) => notifRepo.markAsRead(id),
                  onMarkAllAsRead: () => notifRepo.markAllAsRead(widget.rider?.uid ?? 'rider_01'),
                  onClearAll: () => notifRepo.clearNotifications(widget.rider?.uid ?? 'rider_01'),
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadJobs,
          ),
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: 'Availability Settings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AvailabilitySettingsScreen(rider: widget.rider),
                ),
              );
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentTab,
        children: [
          // Tab 0: Active Jobs & Duty Bar
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DutyToggleBar(
                  rider: widget.rider,
                  riderRepo: widget.riderRepo,
                  isOnline: _isOnline,
                  onToggleOnline: (val) {
                    setState(() => _isOnline = val);
                    if (widget.rider != null && widget.riderRepo != null) {
                      widget.riderRepo!.toggleOnlineStatus(widget.rider!.uid, val);
                    }
                  },
                  onOpenSettings: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AvailabilitySettingsScreen(rider: widget.rider),
                      ),
                    );
                  },
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!_isOnline)
                        const EmptyStateWidget(
                          title: 'You are Offline',
                          description: 'Turn your status switch to ONLINE to receive nearby food delivery jobs.',
                          icon: Icons.power_settings_new,
                        )
                      else if (_jobs.isEmpty)
                        const EmptyStateWidget(
                          title: 'No Active Orders Nearby',
                          description: 'Stay in high demand restaurant zones like Indiranagar & Koramangala to receive orders faster.',
                          icon: Icons.delivery_dining,
                        )
                      else
                        ..._jobs.map((job) => _buildJobCard(job)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Tab 1: Earnings & Payouts Suite
          RiderEarningsScreen(
            rider: widget.rider,
            completedOrders: _jobs,
          ),

          // Tab 2: Profile & KYC
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('RIDER PROFILE & DOCUMENTS', style: AppTypography.titleMedium),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.rider?.name ?? 'Rajesh Kumar', style: AppTypography.titleLarge),
                      Text('${widget.rider?.phone ?? "+91 98765 43210"} • Rating: ⭐ ${widget.rider?.rating.toStringAsFixed(1) ?? "4.8"} / 5.0', style: AppTypography.bodyMedium),
                      const Divider(height: 20),
                      const Text('VEHICLE DETAILS:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      Text('${widget.rider?.vehicleType ?? "Bike"} • ${widget.rider?.vehicleModel ?? "Hero Splendor"} (${widget.rider?.vehicleNumber ?? "KA-05-EJ-1234"})'),
                      const SizedBox(height: 12),
                      const Text('DRIVING LICENSE:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      Text('${widget.rider?.licenseNumber ?? "KA0520180012345"} (Verified & Active)'),
                      const SizedBox(height: 12),
                      const Text('BANK & PAYOUT:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      Text('${widget.rider?.bankName ?? "HDFC Bank"} •••• ${widget.rider?.bankAccountNumber != null && widget.rider!.bankAccountNumber!.length >= 4 ? widget.rider!.bankAccountNumber!.substring(widget.rider!.bankAccountNumber!.length - 4) : "5019"} (${widget.rider?.bankIfscCode ?? "HDFC0001234"})'),
                      const SizedBox(height: 12),
                      const Text('DOCUMENT STATUS:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      const Text('KYC Completed • 100% Active Partner', style: TextStyle(color: AppColors.vegGreen, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (widget.onLogout != null)
                OutlinedButton.icon(
                  icon: const Icon(Icons.logout, color: AppColors.nonVegRed),
                  label: const Text('LOG OUT OF RIDER ACCOUNT', style: TextStyle(color: AppColors.nonVegRed, fontWeight: FontWeight.bold, fontSize: 12)),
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
        currentIndex: _currentTab,
        onTap: (i) => setState(() => _currentTab = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.navigation), label: 'Active Job'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: 'Earnings'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildJobCard(OrderModel job) {
    final isCod = job.paymentMethod == PaymentMethod.cod;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Order #${job.id.substring(job.id.length > 6 ? job.id.length - 6 : 0)}', style: AppTypography.titleMedium),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    job.status.name.toUpperCase(),
                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 11),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.restaurant, size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(child: Text(job.restaurantName, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold))),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(child: Text(job.deliveryAddress.formattedAddress, style: AppTypography.bodySmall)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Customer: ${job.customerName}', style: AppTypography.bodySmall),
                Text(
                  isCod ? 'Collect COD: ${CurrencyFormatter.formatMinor(job.grandTotalMinor)}' : 'PREPAID ONLINE',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    color: isCod ? AppColors.nonVegRed : AppColors.vegGreen,
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            if (job.status != OrderStatus.delivered && job.status != OrderStatus.closed) ...[
              OutlinedButton.icon(
                icon: const Icon(Icons.fullscreen, size: 16),
                label: const Text('OPEN FULL NAVIGATION CONSOLE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  side: BorderSide(color: AppColors.primary.withOpacity(0.5)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ActiveDeliveryScreen(
                        order: job,
                        orderRepo: _orderRepo,
                        onOrderUpdated: (updated) => _loadJobs(),
                        onTripCompleted: () => _loadJobs(),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
            ],
            if (job.status == OrderStatus.readyForPickup)
              AppButton(
                text: 'ARRIVED AT RESTAURANT & PICK UP ➔',
                onPressed: () => _advanceJobStep(job.id, OrderStatus.pickedUp),
              )
            else if (job.status == OrderStatus.pickedUp)
              AppButton(
                text: 'START DELIVERY ROUTE ➔',
                onPressed: () => _advanceJobStep(job.id, OrderStatus.onTheWay),
              )
            else if (job.status == OrderStatus.onTheWay)
              AppButton(
                text: isCod ? 'COLLECT COD & MARK DELIVERED ➔' : 'CONFIRM DELIVERED TO CUSTOMER ➔',
                onPressed: () => _advanceJobStep(
                  job.id,
                  OrderStatus.delivered,
                  isCod: isCod,
                  grandTotalMinor: job.grandTotalMinor,
                ),
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle, color: AppColors.vegGreen, size: 18),
                  const SizedBox(width: 6),
                  Text('Completed & ₹32 Credited', style: AppTypography.bodySmall.copyWith(color: AppColors.vegGreen, fontWeight: FontWeight.bold)),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEarningRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontSize: 12)),
        Text(
          value,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isBold ? AppColors.primary : AppColors.textPrimary,
            fontSize: isBold ? 15 : 12,
          ),
        ),
      ],
    );
  }
}
