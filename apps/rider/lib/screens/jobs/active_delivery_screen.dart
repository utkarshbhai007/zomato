import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';
import 'cod_collection_dialog.dart';
import 'proof_of_delivery_dialog.dart';

class ActiveDeliveryScreen extends StatefulWidget {
  final OrderModel order;
  final OrderRepository orderRepo;
  final Function(OrderModel updatedOrder) onOrderUpdated;
  final VoidCallback onTripCompleted;

  const ActiveDeliveryScreen({
    super.key,
    required this.order,
    required this.orderRepo,
    required this.onOrderUpdated,
    required this.onTripCompleted,
  });

  @override
  State<ActiveDeliveryScreen> createState() => _ActiveDeliveryScreenState();
}

class _ActiveDeliveryScreenState extends State<ActiveDeliveryScreen> {
  late OrderModel _order;
  final Map<String, bool> _itemChecklist = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _order = widget.order;
    for (final it in _order.items) {
      _itemChecklist[it.item.name] = true;
    }
  }

  int _getCurrentStageIndex() {
    switch (_order.status) {
      case OrderStatus.readyForPickup:
      case OrderStatus.riderAssigned:
      case OrderStatus.accepted:
      case OrderStatus.preparing:
        return 0; // To Restaurant
      case OrderStatus.pickedUp:
        return 1; // En Route to Customer
      case OrderStatus.onTheWay:
        return 2; // Arrived at Customer
      case OrderStatus.delivered:
      case OrderStatus.closed:
        return 3; // Completed
      default:
        return 0;
    }
  }

  void _launchGoogleMaps(String destination) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('🗺️ Launching Google Maps Turn-by-Turn navigation to $destination...')),
    );
  }

  void _callParty(String name, String phone) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('📞 Masked privacy call connecting to $name ($phone)...')),
    );
  }

  Future<void> _advanceStage(OrderStatus nextStatus) async {
    setState(() => _isLoading = true);

    final res = await widget.orderRepo.updateOrderStatus(orderId: _order.id, newStatus: nextStatus);
    setState(() => _isLoading = false);

    if (res.isSuccess) {
      final updated = OrderModel(
        id: _order.id,
        customerId: _order.customerId,
        customerName: _order.customerName,
        customerPhone: _order.customerPhone,
        restaurantId: _order.restaurantId,
        restaurantName: _order.restaurantName,
        items: _order.items,
        subtotalMinor: _order.subtotalMinor,
        discountMinor: _order.discountMinor,
        deliveryFeeMinor: _order.deliveryFeeMinor,
        taxMinor: _order.taxMinor,
        grandTotalMinor: _order.grandTotalMinor,
        commissionMinor: _order.commissionMinor,
        riderEarningMinor: _order.riderEarningMinor,
        status: nextStatus,
        paymentStatus: _order.paymentStatus,
        paymentMethod: _order.paymentMethod,
        deliveryAddress: _order.deliveryAddress,
        deliveryInstructions: _order.deliveryInstructions,
        createdAt: _order.createdAt,
      );
      setState(() => _order = updated);
      widget.onOrderUpdated(updated);

      if (nextStatus == OrderStatus.delivered) {
        widget.onTripCompleted();
      }
    }
  }

  Future<void> _handleDeliveryCompletion() async {
    final isCod = _order.paymentMethod == PaymentMethod.cod;

    // 1. If COD, collect cash first
    if (isCod) {
      final cashCollected = await CodCollectionDialog.show(
        context,
        amountMinor: _order.grandTotalMinor,
        customerName: _order.customerName,
      );
      if (cashCollected != true) return;
    }

    // 2. Proof of Delivery OTP check
    final otpVerified = await ProofOfDeliveryDialog.show(
      context,
      customerName: _order.customerName,
    );
    if (otpVerified != true) return;

    // 3. Mark as delivered
    await _advanceStage(OrderStatus.delivered);
  }

  @override
  Widget build(BuildContext context) {
    final int stageIndex = _getCurrentStageIndex();
    final isCod = _order.paymentMethod == PaymentMethod.cod;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text('Trip #${_order.id.substring(_order.id.length > 6 ? _order.id.length - 6 : 0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: Colors.white,
        elevation: 1,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isCod ? AppColors.nonVegRed.withOpacity(0.1) : AppColors.vegGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(
              child: Text(
                isCod ? '💵 COD' : '💳 PREPAID',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isCod ? AppColors.nonVegRed : AppColors.vegGreen),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // 4-Stage Visual Stepper Header
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _buildStageChip(0, 'To Kitchen', stageIndex),
                const SizedBox(width: 4),
                _buildStageDivider(stageIndex > 0),
                const SizedBox(width: 4),
                _buildStageChip(1, 'Pickup', stageIndex),
                const SizedBox(width: 4),
                _buildStageDivider(stageIndex > 1),
                const SizedBox(width: 4),
                _buildStageChip(2, 'On Route', stageIndex),
                const SizedBox(width: 4),
                _buildStageDivider(stageIndex > 2),
                const SizedBox(width: 4),
                _buildStageChip(3, 'Delivered', stageIndex),
              ],
            ),
          ),

          // Scrollable Trip Workspace
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Live Route Navigation Canvas Simulation
                Card(
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Container(
                    height: 140,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.blueGrey.shade800, Colors.blueGrey.shade900],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.navigation, color: Colors.cyanAccent, size: 18),
                                SizedBox(width: 6),
                                Text('LIVE GPS ROUTE ACTIVE', style: TextStyle(color: Colors.cyanAccent, fontSize: 11, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, visualDensity: VisualDensity.compact),
                              icon: const Icon(Icons.map, size: 14, color: Colors.white),
                              label: const Text('GOOGLE MAPS', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                              onPressed: () => _launchGoogleMaps(stageIndex <= 1 ? _order.restaurantName : _order.deliveryAddress.formattedAddress),
                            ),
                          ],
                        ),
                        Text(
                          stageIndex <= 1 ? 'Navigate to: ${_order.restaurantName}' : 'Deliver to: ${_order.customerName}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        Text(
                          stageIndex <= 1 ? 'Indiranagar 100ft Road (~5 mins)' : '${_order.deliveryAddress.formattedAddress} (~12 mins)',
                          style: const TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Restaurant Pickup Card
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('PICKUP RESTAURANT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
                            IconButton(
                              icon: const Icon(Icons.call, color: AppColors.primary, size: 20),
                              onPressed: () => _callParty(_order.restaurantName, '+919876543200'),
                            ),
                          ],
                        ),
                        Text(_order.restaurantName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const Text('100ft Road, HAL 2nd Stage, Indiranagar, Bengaluru', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        const Divider(height: 20),

                        // Itemized food checklist
                        const Text('KITCHEN ITEMS CHECKLIST (VERIFY PACKAGING):', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        const SizedBox(height: 6),
                        ..._order.items.map((it) => CheckboxListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              title: Text('${it.quantity}x ${it.item.name}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              subtitle: it.selectedAddOns.isNotEmpty
                                  ? Text(it.selectedAddOns.map((a) => a.name).join(', '), style: const TextStyle(fontSize: 10, color: AppColors.textSecondary))
                                  : null,
                              value: _itemChecklist[it.item.name] ?? true,
                              activeColor: AppColors.vegGreen,
                              onChanged: (v) => setState(() => _itemChecklist[it.item.name] = v ?? false),
                            )),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Customer Dropoff Card
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('CUSTOMER DROPOFF', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
                            IconButton(
                              icon: const Icon(Icons.phone, color: AppColors.vegGreen, size: 20),
                              onPressed: () => _callParty(_order.customerName, _order.customerPhone),
                            ),
                          ],
                        ),
                        Text(_order.customerName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        Text(_order.deliveryAddress.formattedAddress, style: const TextStyle(fontSize: 12)),
                        if (_order.deliveryInstructions != null && _order.deliveryInstructions!.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.amber.shade300),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.info_outline, color: Colors.amber, size: 16),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Special Note: ${_order.deliveryInstructions!}',
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Trip Earning:', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            Text(CurrencyFormatter.formatMinor(_order.riderEarningMinor > 0 ? _order.riderEarningMinor : 4800), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.vegGreen)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),

          // Bottom Action Stepper Bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, -2)),
              ],
            ),
            child: _buildBottomActionButton(stageIndex, isCod),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionButton(int stageIndex, bool isCod) {
    if (stageIndex == 0) {
      return AppButton(
        text: 'ARRIVED AT RESTAURANT ➔',
        isLoading: _isLoading,
        onPressed: () => _advanceStage(OrderStatus.pickedUp),
      );
    } else if (stageIndex == 1) {
      return AppButton(
        text: 'CONFIRM ITEMS PICKED UP ➔',
        isLoading: _isLoading,
        onPressed: () => _advanceStage(OrderStatus.onTheWay),
      );
    } else if (stageIndex == 2) {
      return AppButton(
        text: isCod ? 'COLLECT COD & COMPLETE DELIVERY ➔' : 'CONFIRM CUSTOMER DELIVERY ➔',
        isLoading: _isLoading,
        onPressed: _handleDeliveryCompletion,
      );
    } else {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle, color: AppColors.vegGreen, size: 20),
          const SizedBox(width: 8),
          const Text('DELIVERY COMPLETED ✅', style: TextStyle(color: AppColors.vegGreen, fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      );
    }
  }

  Widget _buildStageChip(int index, String label, int currentStage) {
    final isDone = currentStage > index;
    final isCurrent = currentStage == index;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: isDone ? AppColors.vegGreen : (isCurrent ? AppColors.primary : Colors.grey.shade200),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: (isDone || isCurrent) ? Colors.white : Colors.grey.shade700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStageDivider(bool isDone) {
    return Container(
      width: 8,
      height: 2,
      color: isDone ? AppColors.vegGreen : Colors.grey.shade300,
    );
  }
}
