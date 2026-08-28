import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'rider_kyc_modal.dart';

class RiderDetailModal extends StatefulWidget {
  final AdminRiderModel rider;
  final Function(AdminRiderModel updated) onUpdated;

  const RiderDetailModal({
    super.key,
    required this.rider,
    required this.onUpdated,
  });

  static void show(
    BuildContext context, {
    required AdminRiderModel rider,
    required Function(AdminRiderModel updated) onUpdated,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => RiderDetailModal(
        rider: rider,
        onUpdated: onUpdated,
      ),
    );
  }

  @override
  State<RiderDetailModal> createState() => _RiderDetailModalState();
}

class _RiderDetailModalState extends State<RiderDetailModal> with SingleTickerProviderStateMixin {
  late AdminRiderModel _rider;
  late TabController _tabController;

  final List<Map<String, dynamic>> _trips = [
    {
      'orderId': 'ORD_4891',
      'restaurant': 'Spice Junction Biryani',
      'customer': 'Utkarsh Anand (Indiranagar)',
      'distance': '3.2 km',
      'payoutMinor': 6500, // ₹65.00
      'status': 'Delivered',
      'time': '35 mins ago',
    },
    {
      'orderId': 'ORD_4820',
      'restaurant': 'Punjab Grill',
      'customer': 'Priya Sharma (Koramangala)',
      'distance': '4.8 km',
      'payoutMinor': 8500, // ₹85.00
      'status': 'Delivered',
      'time': '2 hours ago',
    },
    {
      'orderId': 'ORD_4710',
      'restaurant': 'Burger King Express',
      'customer': 'Sarah Thomas (HSR)',
      'distance': '2.1 km',
      'payoutMinor': 5000, // ₹50.00
      'status': 'Delivered',
      'time': '4 hours ago',
    },
  ];

  @override
  void initState() {
    super.initState();
    _rider = widget.rider;
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _toggleSuspend() {
    final isSuspended = _rider.status == 'suspended';
    final newStatus = isSuspended ? 'active' : 'suspended';

    final updated = AdminRiderModel(
      uid: _rider.uid,
      name: _rider.name,
      phone: _rider.phone,
      email: _rider.email,
      vehicleType: _rider.vehicleType,
      vehicleNumber: _rider.vehicleNumber,
      licenseNumber: _rider.licenseNumber,
      nationalIdNumber: _rider.nationalIdNumber,
      bankAccountNumber: _rider.bankAccountNumber,
      bankIfsc: _rider.bankIfsc,
      status: newStatus,
      isOnline: isSuspended ? true : false,
      isBusy: false,
      currentLat: _rider.currentLat,
      currentLng: _rider.currentLng,
      lastHeartbeat: _rider.lastHeartbeat,
      batteryPercent: _rider.batteryPercent,
      rating: _rider.rating,
      totalDeliveries: _rider.totalDeliveries,
      totalEarningsMinor: _rider.totalEarningsMinor,
      codCollectedMinor: _rider.codCollectedMinor,
      acceptanceRate: _rider.acceptanceRate,
      completionRate: _rider.completionRate,
      cancellationRate: _rider.cancellationRate,
      rejectionReason: isSuspended ? null : 'Suspended by platform fleet operations',
    );

    setState(() => _rider = updated);
    widget.onUpdated(updated);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(isSuspended ? 'Rider "${_rider.name}" account reactivated.' : 'Rider "${_rider.name}" account suspended.')),
    );
  }

  void _toggleForceDuty() {
    final bool newOnline = !_rider.isOnline;

    final updated = AdminRiderModel(
      uid: _rider.uid,
      name: _rider.name,
      phone: _rider.phone,
      email: _rider.email,
      vehicleType: _rider.vehicleType,
      vehicleNumber: _rider.vehicleNumber,
      licenseNumber: _rider.licenseNumber,
      nationalIdNumber: _rider.nationalIdNumber,
      bankAccountNumber: _rider.bankAccountNumber,
      bankIfsc: _rider.bankIfsc,
      status: _rider.status,
      isOnline: newOnline,
      isBusy: false,
      currentLat: _rider.currentLat,
      currentLng: _rider.currentLng,
      lastHeartbeat: 'Just now',
      batteryPercent: _rider.batteryPercent,
      rating: _rider.rating,
      totalDeliveries: _rider.totalDeliveries,
      totalEarningsMinor: _rider.totalEarningsMinor,
      codCollectedMinor: _rider.codCollectedMinor,
      acceptanceRate: _rider.acceptanceRate,
      completionRate: _rider.completionRate,
      cancellationRate: _rider.cancellationRate,
    );

    setState(() => _rider = updated);
    widget.onUpdated(updated);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Duty status toggled to ${newOnline ? "ONLINE" : "OFFLINE"} for "${_rider.name}".')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isSuspended = _rider.status == 'suspended';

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
                      child: const Icon(Icons.two_wheeler, color: AppColors.primary, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(_rider.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(width: 8),
                            _buildDutyBadge(),
                          ],
                        ),
                        Text('${_rider.phone} • ${_rider.vehicleType} (${_rider.vehicleNumber})', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ],
                ),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const Divider(height: 16),

            // Key Fleet KPI Pill
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Expanded(child: _buildStatItem('Total Earned', CurrencyFormatter.formatMinor(_rider.totalEarningsMinor), AppColors.vegGreen)),
                  Expanded(child: _buildStatItem('Completed Trips', '${_rider.totalDeliveries}', AppColors.textPrimary)),
                  Expanded(child: _buildStatItem('Rating', '⭐ ${_rider.rating}', Colors.amber.shade800)),
                  Expanded(child: _buildStatItem('COD in Hand', CurrencyFormatter.formatMinor(_rider.codCollectedMinor), AppColors.primary)),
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
                Tab(text: 'Live GPS & Device'),
                Tab(text: 'Trip History'),
                Tab(text: 'Earnings & Payouts'),
                Tab(text: 'Performance Metrics'),
              ],
            ),
            const SizedBox(height: 10),

            // Tab Views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Tab 0: Live GPS & Telematics
                  ListView(
                    children: [
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade200)),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('LIVE FLEET GPS TELEMATICS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                              const SizedBox(height: 10),
                              _buildGpsRow(Icons.my_location, 'Current Coordinates', '${_rider.currentLat.toStringAsFixed(4)}, ${_rider.currentLng.toStringAsFixed(4)} (Indiranagar 100ft Rd, BLR)'),
                              _buildGpsRow(Icons.wifi, 'Server Heartbeat Ping', '${_rider.lastHeartbeat} (Active WebRTC Ping)'),
                              _buildGpsRow(Icons.battery_charging_full, 'Device Battery Level', '${_rider.batteryPercent}% (Normal Power Mode)'),
                              _buildGpsRow(Icons.speed, 'Current Speed & Transit', _rider.isBusy ? '24 km/h (In-Transit to Customer)' : 'Stationary (Waiting at Hotspot)'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Tab 1: Trip History
                  ListView(
                    children: _trips.map((trip) {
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
                                    Text(trip['restaurant'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                    Text('#${trip['orderId']} ➔ ${trip['customer']}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary), overflow: TextOverflow.ellipsis),
                                    Text('${trip['distance']} • ${trip['time']}', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(CurrencyFormatter.formatMinor(trip['payoutMinor'] as int), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.vegGreen)),
                                  const SizedBox(height: 2),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(color: AppColors.vegGreen.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                                    child: const Text('DELIVERED', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: AppColors.vegGreen)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  // Tab 2: Earnings & Payout Ledger
                  ListView(
                    children: [
                      _buildPerformanceRow('Total Lifetime Earnings', CurrencyFormatter.formatMinor(_rider.totalEarningsMinor), Icons.monetization_on, AppColors.vegGreen),
                      _buildPerformanceRow('Cash on Delivery (COD) Collected', CurrencyFormatter.formatMinor(_rider.codCollectedMinor), Icons.payments_outlined, AppColors.primary),
                      _buildPerformanceRow('Last Bank Settlement Slip', '₹ 4,280.00 (UTR: HDFCR5202608240098124)', Icons.account_balance, Colors.blue.shade700),
                      _buildPerformanceRow('Next Scheduled Payout', 'Monday 10:00 AM (Automated NEFT)', Icons.calendar_month, AppColors.textSecondary),
                    ],
                  ),

                  // Tab 3: Performance Metrics
                  ListView(
                    children: [
                      _buildPerformanceRow('Order Acceptance Rate', '${_rider.acceptanceRate}%', Icons.check_circle_outline, AppColors.vegGreen),
                      _buildPerformanceRow('Delivery Completion Rate', '${_rider.completionRate}%', Icons.task_alt, AppColors.vegGreen),
                      _buildPerformanceRow('Cancellation / Rejection Rate', '${_rider.cancellationRate}% (Excellent)', Icons.cancel_outlined, AppColors.primary),
                      _buildPerformanceRow('Average Trip Delivery Time', '22 Minutes', Icons.timer_outlined, Colors.blue.shade700),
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
                    icon: Icon(_rider.isOnline ? Icons.power_settings_new : Icons.play_arrow, size: 16),
                    label: Text(_rider.isOnline ? 'FORCE OFFLINE' : 'SET ONLINE', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                    onPressed: _toggleForceDuty,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: Icon(isSuspended ? Icons.lock_open : Icons.block, size: 16, color: Colors.white),
                    label: Text(isSuspended ? 'REACTIVATE RIDER' : 'SUSPEND RIDER', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isSuspended ? AppColors.vegGreen : AppColors.nonVegRed,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: _toggleSuspend,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDutyBadge() {
    if (_rider.status == 'suspended') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: AppColors.nonVegRed.withOpacity(0.12), borderRadius: BorderRadius.circular(6)),
        child: const Text('SUSPENDED', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.nonVegRed)),
      );
    }

    if (_rider.isBusy) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: Colors.amber.shade100, borderRadius: BorderRadius.circular(6)),
        child: const Text('ON ACTIVE TRIP', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.brown)),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _rider.isOnline ? AppColors.vegGreen.withOpacity(0.12) : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        _rider.isOnline ? 'ONLINE (ON DUTY)' : 'OFFLINE',
        style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: _rider.isOnline ? AppColors.vegGreen : Colors.grey.shade700),
      ),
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

  Widget _buildGpsRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary), overflow: TextOverflow.ellipsis)),
        ],
      ),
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
        trailing: Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
      ),
    );
  }
}
