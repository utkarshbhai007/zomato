import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';

class CartCheckoutScreen extends StatefulWidget {
  final List<CartItemModel> items;
  final Function(OrderModel) onOrderPlaced;

  const CartCheckoutScreen({
    super.key,
    required this.items,
    required this.onOrderPlaced,
  });

  @override
  State<CartCheckoutScreen> createState() => _CartCheckoutScreenState();
}

class _CartCheckoutScreenState extends State<CartCheckoutScreen> {
  final TextEditingController _couponController = TextEditingController(text: 'WELCOME50');
  final TextEditingController _instructionsController = TextEditingController();
  PaymentMethod _paymentMethod = PaymentMethod.razorpay;
  bool _isPlacingOrder = false;
  int _appliedDiscountMinor = 5000; // ₹50 discount for WELCOME50

  bool _isScheduled = false;
  String _selectedSlot = 'Today 8:00 PM - 8:30 PM';
  final List<String> _timeSlots = [
    'Today 8:00 PM - 8:30 PM',
    'Today 9:00 PM - 9:30 PM',
    'Tomorrow 1:00 PM - 1:30 PM',
    'Tomorrow 8:00 PM - 8:30 PM',
  ];

  int get _subtotalMinor => widget.items.fold(0, (sum, i) => sum + i.itemTotalMinor);
  int get _deliveryFeeMinor => 4000; // ₹40.00
  int get _taxMinor => (((_subtotalMinor - _appliedDiscountMinor) * 0.05)).round(); // 5% GST
  int get _grandTotalMinor => _subtotalMinor - _appliedDiscountMinor + _deliveryFeeMinor + _taxMinor;

  void _applyCoupon() {
    if (_couponController.text.trim().toUpperCase() == 'WELCOME50') {
      setState(() => _appliedDiscountMinor = 5000);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Coupon WELCOME50 applied! Saved ₹50.00')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid coupon code')),
      );
    }
  }

  Future<void> _placeOrder() async {
    setState(() => _isPlacingOrder = true);
    await Future.delayed(const Duration(milliseconds: 800));

    const mockAddress = AddressModel(
      id: 'addr_1',
      userId: 'user_demo',
      label: 'Home',
      lat: 12.9716,
      lng: 77.5946,
      formattedAddress: 'Indiranagar, Bengaluru, Karnataka',
    );

    final newOrder = OrderModel(
      id: 'ORD_${DateTime.now().millisecondsSinceEpoch}',
      customerId: 'user_demo',
      customerName: 'Demo Customer',
      customerPhone: '+919876543210',
      restaurantId: 'rest_1',
      restaurantName: 'Spice Junction Biryani & Curry',
      items: widget.items,
      subtotalMinor: _subtotalMinor,
      discountMinor: _appliedDiscountMinor,
      deliveryFeeMinor: _deliveryFeeMinor,
      taxMinor: _taxMinor,
      grandTotalMinor: _grandTotalMinor,
      commissionMinor: (_subtotalMinor * 0.15).round(),
      riderEarningMinor: 3200,
      status: OrderStatus.placed,
      paymentStatus: _paymentMethod == PaymentMethod.cod ? PaymentStatus.pending : PaymentStatus.paid,
      paymentMethod: _paymentMethod,
      deliveryAddress: mockAddress,
      deliveryInstructions: _instructionsController.text,
      scheduledDeliveryTime: _isScheduled ? DateTime.now().add(const Duration(hours: 3)) : null,
      createdAt: DateTime.now(),
      razorpayOrderId: 'rzp_order_mock_123',
    );

    setState(() => _isPlacingOrder = false);
    widget.onOrderPlaced(newOrder);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: widget.items.isEmpty
          ? const EmptyStateWidget(
              title: 'Your Cart is Empty',
              description: 'Explore nearby restaurants and add delicious meals to cart!',
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Order Items List
                  const Text('ORDER ITEMS', style: AppTypography.titleMedium),
                  const SizedBox(height: 8),
                  ...widget.items.map((cartItem) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            StatusChip.vegBadge(cartItem.item.isVeg),
                            const SizedBox(width: 8),
                            Expanded(child: Text(cartItem.item.name, style: AppTypography.bodyLarge)),
                            Text('x${cartItem.quantity}', style: AppTypography.bodyMedium),
                            const SizedBox(width: 12),
                            Text(
                              CurrencyFormatter.formatMinor(cartItem.itemTotalMinor),
                              style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      )),
                  const Divider(height: 32),

                  // Delivery Timing (Instant vs Scheduled)
                  const Text('DELIVERY SCHEDULE', style: AppTypography.titleMedium),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Instant Delivery (25-35m)'),
                        selected: !_isScheduled,
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(color: !_isScheduled ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.bold),
                        onSelected: (val) {
                          if (val) setState(() => _isScheduled = false);
                        },
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Schedule for Later 🕒'),
                        selected: _isScheduled,
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(color: _isScheduled ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.bold),
                        onSelected: (val) {
                          if (val) setState(() => _isScheduled = true);
                        },
                      ),
                    ],
                  ),
                  if (_isScheduled) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _selectedSlot,
                      decoration: const InputDecoration(
                        labelText: 'Select Preferred Time Slot',
                        prefixIcon: Icon(Icons.schedule),
                      ),
                      items: _timeSlots.map((slot) => DropdownMenuItem(value: slot, child: Text(slot))).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedSlot = val);
                      },
                    ),
                  ],
                  const Divider(height: 32),

                  // Coupon Application
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _couponController,
                          decoration: const InputDecoration(
                            hintText: 'Enter Coupon Code',
                            prefixIcon: Icon(Icons.confirmation_number_outlined),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 90,
                        child: AppButton(
                          text: 'APPLY',
                          variant: AppButtonVariant.secondary,
                          onPressed: _applyCoupon,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 32),

                  // Payment Method Selection
                  const Text('PAYMENT METHOD', style: AppTypography.titleMedium),
                  const SizedBox(height: 8),
                  RadioGroup<PaymentMethod>(
                    groupValue: _paymentMethod,
                    onChanged: (val) {
                      if (val != null) setState(() => _paymentMethod = val);
                    },
                    child: Column(
                      children: [
                        RadioListTile<PaymentMethod>(
                          title: const Text('Razorpay (UPI / Cards / NetBanking)'),
                          value: PaymentMethod.razorpay,
                        ),
                        RadioListTile<PaymentMethod>(
                          title: const Text('Customer Wallet (Balance: ₹1,000.00)'),
                          value: PaymentMethod.wallet,
                        ),
                        RadioListTile<PaymentMethod>(
                          title: const Text('Cash on Delivery (COD)'),
                          value: PaymentMethod.cod,
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 32),

                  // Bill Breakdown
                  const Text('BILL DETAILS', style: AppTypography.titleMedium),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Item Subtotal', style: AppTypography.bodyMedium),
                      Text(CurrencyFormatter.formatMinor(_subtotalMinor), style: AppTypography.bodyMedium),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Coupon Discount', style: AppTypography.bodyMedium),
                      Text('-${CurrencyFormatter.formatMinor(_appliedDiscountMinor)}', style: AppTypography.bodyMedium.copyWith(color: AppColors.successGreen)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Delivery Fee', style: AppTypography.bodyMedium),
                      Text(CurrencyFormatter.formatMinor(_deliveryFeeMinor), style: AppTypography.bodyMedium),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Taxes & Charges (5% GST)', style: AppTypography.bodyMedium),
                      Text(CurrencyFormatter.formatMinor(_taxMinor), style: AppTypography.bodyMedium),
                    ],
                  ),
                  const Divider(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Grand Total', style: AppTypography.titleLarge),
                      Text(
                        CurrencyFormatter.formatMinor(_grandTotalMinor),
                        style: AppTypography.titleLarge.copyWith(color: AppColors.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  AppButton(
                    text: 'PAY & PLACE ORDER (${CurrencyFormatter.formatMinor(_grandTotalMinor)})',
                    isLoading: _isPlacingOrder,
                    onPressed: _placeOrder,
                  ),
                ],
              ),
            ),
    );
  }
}
