 import 'dart:async';
import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';

class CheckoutScreen extends StatefulWidget {
  final List<CartItemModel> items;
  final RestaurantModel? restaurant;
  final String? appliedCouponCode;
  final int appliedDiscountMinor;
  final Function(OrderModel) onOrderSuccess;
  final VoidCallback onBack;

  const CheckoutScreen({
    super.key,
    required this.items,
    this.restaurant,
    this.appliedCouponCode,
    this.appliedDiscountMinor = 0,
    required this.onOrderSuccess,
    required this.onBack,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final OrderRepository _orderRepo = FirestoreOrderRepository();
  final TextEditingController _phoneController = TextEditingController(text: '+919876543210');
  final TextEditingController _customInstructionsController = TextEditingController();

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

  final List<String> _quickInstructionPills = [
    'Leave at door',
    'Don\'t ring bell',
    'Avoid calling',
    'Leave with guard',
    'Pet in house 🐕',
  ];

  final Set<String> _selectedInstructions = {'Leave at door'};

  late AddressModel _selectedAddress;
  PaymentMethod _paymentMethod = PaymentMethod.razorpay;
  String _onlinePaymentMethod = 'UPI (Google Pay / PhonePe)';
  bool _termsAcknowledged = true;
  bool _isPlacingOrder = false;
  late final String _idempotencyKey;

  @override
  void initState() {
    super.initState();
    _selectedAddress = _savedAddresses.first;
    _idempotencyKey = 'IDEM_${DateTime.now().millisecondsSinceEpoch}';
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _customInstructionsController.dispose();
    super.dispose();
  }

  int get _subtotalMinor => widget.items.fold(0, (sum, i) => sum + i.itemTotalMinor);
  int get _deliveryFeeMinor => _subtotalMinor > 50000 ? 0 : 4000;
  int get _taxMinor => (((_subtotalMinor - widget.appliedDiscountMinor) * 0.05)).round().clamp(0, 999999);
  int get _platformFeeMinor => 500;
  int get _grandTotalMinor =>
      (_subtotalMinor - widget.appliedDiscountMinor + _deliveryFeeMinor + _taxMinor + _platformFeeMinor).clamp(0, 9999999);

  void _showAddAddressModal() {
    final flatController = TextEditingController();
    final landmarkController = TextEditingController();
    final pincodeController = TextEditingController();
    String selectedLabel = 'Home';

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
                  const Text('Add New Delivery Address', style: AppTypography.titleMedium),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                ],
              ),
              const Divider(),
              const SizedBox(height: 8),

              // Address Label Selector
              Row(
                children: ['Home', 'Work', 'Other'].map((lbl) {
                  final isSelected = selectedLabel == lbl;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(lbl),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary),
                      onSelected: (_) => setModalState(() => selectedLabel = lbl),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: flatController,
                decoration: const InputDecoration(
                  labelText: 'House / Flat / Block No.*',
                  prefixIcon: Icon(Icons.home_outlined),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: landmarkController,
                decoration: const InputDecoration(
                  labelText: 'Landmark / Area / Street*',
                  prefixIcon: Icon(Icons.map_outlined),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: pincodeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Pincode*',
                  prefixIcon: Icon(Icons.pin_drop_outlined),
                ),
              ),
              const SizedBox(height: 16),
              AppButton(
                text: 'SAVE & DELIVER HERE',
                onPressed: () {
                  if (flatController.text.trim().isEmpty || landmarkController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please fill all required address fields')),
                    );
                    return;
                  }

                  final newAddress = AddressModel(
                    id: 'addr_${DateTime.now().millisecondsSinceEpoch}',
                    userId: 'user_demo',
                    label: selectedLabel,
                    lat: 12.9716,
                    lng: 77.5946,
                    formattedAddress:
                        '${flatController.text.trim()}, ${landmarkController.text.trim()}, Bengaluru - ${pincodeController.text.trim().isNotEmpty ? pincodeController.text.trim() : "560103"}',
                  );

                  setState(() {
                    _savedAddresses.add(newAddress);
                    _selectedAddress = newAddress;
                  });
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Delivery location updated to: ${newAddress.label}')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMapPinConfirmationDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Map Location Pin 📍'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Verify your delivery coordinates for precise rider navigation:', style: TextStyle(fontSize: 12)),
            const SizedBox(height: 12),
            Container(
              height: 160,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Colors.grey.shade100,
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: const VisualOrderMapWidget(
                  status: OrderStatus.onTheWay,
                  restaurantName: 'Spice Junction',
                  customerAddress: 'Bellandur, Bengaluru',
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text('GPS Pin: ${_selectedAddress.lat.toStringAsFixed(4)}, ${_selectedAddress.lng.toStringAsFixed(4)}',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
            Text(_selectedAddress.formattedAddress, style: const TextStyle(fontSize: 11)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('EDIT PIN'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Map location pin confirmed!')),
              );
            },
            child: const Text('CONFIRM PIN', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showPaymentFailureRecoveryModal() {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 54, color: AppColors.nonVegRed),
            const SizedBox(height: 12),
            const Text('Payment Incomplete', style: AppTypography.titleLarge),
            const SizedBox(height: 6),
            const Text(
              'Your UPI payment was interrupted or timed out. Don\'t worry, your money is safe and your cart is preserved.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            AppButton(
              text: 'RETRY RAZORPAY UPI',
              onPressed: () {
                Navigator.pop(ctx);
                _processOrder();
              },
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                Navigator.pop(ctx);
                setState(() => _paymentMethod = PaymentMethod.cod);
                _processOrder();
              },
              child: const Text('SWITCH TO CASH ON DELIVERY (COD)',
                  style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _processOrder() async {
    if (!_termsAcknowledged) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please accept the cancellation & refund terms to proceed')),
      );
      return;
    }

    final phone = _phoneController.text.trim();
    if (phone.isEmpty || phone.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid 10-digit contact phone number')),
      );
      return;
    }

    setState(() => _isPlacingOrder = true);

    try {
      final combinedInstructions = [
        ..._selectedInstructions,
        if (_customInstructionsController.text.trim().isNotEmpty) _customInstructionsController.text.trim(),
      ].join(' • ');

      final restaurantId = widget.restaurant?.id ?? widget.items.first.item.restaurantId;

      final res = await _orderRepo.createOrder(
        restaurantId: restaurantId,
        items: widget.items,
        deliveryAddress: _selectedAddress,
        couponCode: widget.appliedCouponCode,
        paymentMethod: _paymentMethod,
        idempotencyKey: _idempotencyKey,
        deliveryInstructions: combinedInstructions.isNotEmpty ? combinedInstructions : null,
        customerName: 'Demo Customer',
        customerPhone: phone,
      );

      if (res.isSuccess && mounted) {
        final order = res.successOrNull!;
        widget.onOrderSuccess(order);
      } else {
        if (mounted) {
          _showPaymentFailureRecoveryModal();
        }
      }
    } catch (_) {
      if (mounted) {
        _showPaymentFailureRecoveryModal();
      }
    } finally {
      if (mounted) {
        setState(() => _isPlacingOrder = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Checkout & Payment', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: widget.onBack,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. Delivery Address Card with Map Pin Trigger
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.location_on, color: AppColors.primary, size: 20),
                          SizedBox(width: 8),
                          Text('DELIVERY LOCATION', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        ],
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.add, size: 16, color: AppColors.primary),
                        label: const Text('Add New', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12)),
                        onPressed: _showAddAddressModal,
                      ),
                    ],
                  ),
                  const Divider(),
                  ..._savedAddresses.map((addr) => RadioListTile<AddressModel>(
                        value: addr,
                        groupValue: _selectedAddress,
                        contentPadding: EdgeInsets.zero,
                        title: Row(
                          children: [
                            Text(addr.label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            const SizedBox(width: 8),
                            if (addr == _selectedAddress)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryLight,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text('DEFAULT', style: TextStyle(color: AppColors.primary, fontSize: 9, fontWeight: FontWeight.bold)),
                              ),
                          ],
                        ),
                        subtitle: Text(addr.formattedAddress, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        activeColor: AppColors.primary,
                        onChanged: (val) => setState(() => _selectedAddress = val!),
                      )),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 38),
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: const Icon(Icons.pin_drop, color: AppColors.primary, size: 16),
                    label: const Text('Confirm Map Location Pin 📍', style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
                    onPressed: _showMapPinConfirmationDialog,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 2. Recipient Contact Phone & Delivery Instructions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('RECIPIENT & DELIVERY INSTRUCTIONS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 12),
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Contact Phone Number*',
                    hintText: '+91 98765 43210',
                    prefixIcon: Icon(Icons.phone_outlined, size: 18),
                  ),
                ),
                const SizedBox(height: 14),
                const Text('Delivery Instructions:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _quickInstructionPills.map((inst) {
                    final isSelected = _selectedInstructions.contains(inst);
                    return FilterChip(
                      label: Text(inst, style: TextStyle(fontSize: 11, color: isSelected ? Colors.white : AppColors.textPrimary)),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      onSelected: (val) {
                        setState(() {
                          if (val) {
                            _selectedInstructions.add(inst);
                          } else {
                            _selectedInstructions.remove(inst);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _customInstructionsController,
                  decoration: const InputDecoration(
                    hintText: 'Additional notes (e.g. Ring doorbell twice)',
                    hintStyle: TextStyle(fontSize: 11),
                    prefixIcon: Icon(Icons.edit_note, size: 18),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 3. Payment Method Selection
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('PAYMENT METHOD', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 8),
                  RadioListTile<PaymentMethod>(
                    value: PaymentMethod.razorpay,
                    groupValue: _paymentMethod,
                    contentPadding: EdgeInsets.zero,
                    title: Row(
                      children: [
                        const Text('Razorpay Online Payment', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: AppColors.successGreen, borderRadius: BorderRadius.circular(4)),
                          child: const Text('RECOMMENDED', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    subtitle: const Text('Google Pay, PhonePe, Paytm, Cards, NetBanking',
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    activeColor: AppColors.primary,
                    onChanged: (val) => setState(() => _paymentMethod = val!),
                  ),
                  RadioListTile<PaymentMethod>(
                    value: PaymentMethod.cod,
                    groupValue: _paymentMethod,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Cash on Delivery (COD)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: const Text('Pay with cash or UPI QR on delivery',
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    activeColor: AppColors.primary,
                    onChanged: (val) => setState(() => _paymentMethod = val!),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 4. Final Bill Breakdown Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('PRICE BREAKDOWN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Item Total (${widget.items.fold(0, (s, i) => s + i.quantity)} items)', style: const TextStyle(fontSize: 13)),
                    Text(CurrencyFormatter.formatMinor(_subtotalMinor), style: const TextStyle(fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Delivery Fee', style: TextStyle(fontSize: 13)),
                    Text(
                      _deliveryFeeMinor == 0 ? 'FREE' : CurrencyFormatter.formatMinor(_deliveryFeeMinor),
                      style: TextStyle(
                        fontSize: 13,
                        color: _deliveryFeeMinor == 0 ? AppColors.vegGreen : AppColors.textPrimary,
                        fontWeight: _deliveryFeeMinor == 0 ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Platform Fee', style: TextStyle(fontSize: 13)),
                    Text('₹5.00', style: TextStyle(fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Restaurant GST (5%)', style: TextStyle(fontSize: 13)),
                    Text(CurrencyFormatter.formatMinor(_taxMinor), style: const TextStyle(fontSize: 13)),
                  ],
                ),
                if (widget.appliedDiscountMinor > 0) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Coupon Discount (${widget.appliedCouponCode})',
                          style: const TextStyle(fontSize: 13, color: AppColors.vegGreen, fontWeight: FontWeight.bold)),
                      Text('- ${CurrencyFormatter.formatMinor(widget.appliedDiscountMinor)}',
                          style: const TextStyle(fontSize: 13, color: AppColors.vegGreen, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('FINAL TOTAL', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    Text(CurrencyFormatter.formatMinor(_grandTotalMinor),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 5. Terms & Cancellation Policy Acknowledgement
          CheckboxListTile(
            value: _termsAcknowledged,
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'I acknowledge the 60-second free cancellation policy and agree to the Terms of Service & Refund Policy.',
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
            activeColor: AppColors.primary,
            onChanged: (val) => setState(() => _termsAcknowledged = val ?? false),
          ),
          const SizedBox(height: 24),

          // 6. Place Order Button
          AppButton(
            text: 'PAY & PLACE ORDER (${CurrencyFormatter.formatMinor(_grandTotalMinor)})',
            isLoading: _isPlacingOrder,
            onPressed: _processOrder,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
