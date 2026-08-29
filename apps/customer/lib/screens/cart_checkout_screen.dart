import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';

class CartCheckoutScreen extends StatefulWidget {
  final List<CartItemModel> items;
  final Function(OrderModel) onOrderPlaced;
  final Function(String itemId, int newQuantity)? onUpdateQuantity;
  final Function(String itemId)? onRemoveItem;
  final VoidCallback? onClearCart;
  final VoidCallback? onBrowseMenu;
  final Function(String? couponCode, int discountMinor)? onProceedToCheckout;
  final RestaurantModel? restaurant;

  const CartCheckoutScreen({
    super.key,
    required this.items,
    required this.onOrderPlaced,
    this.onUpdateQuantity,
    this.onRemoveItem,
    this.onClearCart,
    this.onBrowseMenu,
    this.onProceedToCheckout,
    this.restaurant,
  });

  @override
  State<CartCheckoutScreen> createState() => _CartCheckoutScreenState();
}

class _CartCheckoutScreenState extends State<CartCheckoutScreen> {
  final OrderRepository _orderRepo = FirestoreOrderRepository();
  final TextEditingController _couponController = TextEditingController(text: 'WELCOME50');
  final TextEditingController _instructionsController = TextEditingController();

  final List<AddressModel> _savedAddresses = [
    const AddressModel(
      id: 'addr_1',
      userId: 'user_demo',
      label: 'Home',
      lat: 12.9716,
      lng: 77.5946,
      formattedAddress: 'Flat 402, Green Glen Layout, Bellandur, Bengaluru',
    ),
    const AddressModel(
      id: 'addr_2',
      userId: 'user_demo',
      label: 'Work / Office',
      lat: 12.9352,
      lng: 77.6245,
      formattedAddress: 'Tech Park, 5th Floor, Koramangala 7th Block, Bengaluru',
    ),
  ];

  final List<Map<String, dynamic>> _availableCoupons = [
    {
      'code': 'WELCOME50',
      'title': '50% OFF UP TO ₹100',
      'description': 'Valid on all orders above ₹199. Max discount ₹100.',
      'minOrderMinor': 19900,
      'discountPercent': 0.50,
      'maxDiscountMinor': 10000,
    },
    {
      'code': 'PRIBITE100',
      'title': 'FLAT ₹100 OFF',
      'description': 'On minimum order value of ₹300. Flat discount ₹100.',
      'minOrderMinor': 30000,
      'discountPercent': 0.0,
      'flatDiscountMinor': 10000,
    },
    {
      'code': 'FESTIVE20',
      'title': '20% OFF UP TO ₹150',
      'description': 'Festive season special discount on all orders.',
      'minOrderMinor': 25000,
      'discountPercent': 0.20,
      'maxDiscountMinor': 15000,
    },
  ];

  late AddressModel _selectedAddress;
  PaymentMethod _paymentMethod = PaymentMethod.razorpay;
  String _onlinePaymentSubtype = 'UPI (Google Pay / PhonePe)';
  bool _isPlacingOrder = false;
  int _appliedDiscountMinor = 5000; // ₹50 discount for WELCOME50
  String? _appliedCouponCode = 'WELCOME50';
  static const int _minOrderThresholdMinor = 15000; // ₹150.00 minimum order

  @override
  void initState() {
    super.initState();
    _selectedAddress = _savedAddresses.first;
    _recalculateDiscount();
  }

  int get _subtotalMinor => widget.items.fold(0, (sum, i) => sum + i.itemTotalMinor);
  int get _deliveryFeeMinor => _subtotalMinor > 50000 ? 0 : 4000; // Free delivery above ₹500
  int get _taxMinor => (((_subtotalMinor - _appliedDiscountMinor) * 0.05)).round().clamp(0, 999999); // 5% GST
  int get _platformFeeMinor => 500; // ₹5.00 platform fee
  int get _grandTotalMinor =>
      (_subtotalMinor - _appliedDiscountMinor + _deliveryFeeMinor + _taxMinor + _platformFeeMinor).clamp(0, 9999999);

  bool get _meetsMinOrder => _subtotalMinor >= _minOrderThresholdMinor;

  void _recalculateDiscount() {
    if (_appliedCouponCode == 'WELCOME50') {
      _appliedDiscountMinor = (_subtotalMinor * 0.5).round().clamp(0, 10000);
    } else if (_appliedCouponCode == 'PRIBITE100') {
      _appliedDiscountMinor = _subtotalMinor >= 30000 ? 10000 : 0;
    } else if (_appliedCouponCode == 'FESTIVE20') {
      _appliedDiscountMinor = (_subtotalMinor * 0.2).round().clamp(0, 15000);
    } else {
      _appliedDiscountMinor = 0;
    }
  }

  void _applyCoupon(String code) {
    final cleanCode = code.trim().toUpperCase();
    if (cleanCode == 'WELCOME50') {
      setState(() {
        _appliedCouponCode = 'WELCOME50';
        _couponController.text = 'WELCOME50';
        _recalculateDiscount();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('🎉 Coupon WELCOME50 applied! Saved ${CurrencyFormatter.formatMinor(_appliedDiscountMinor)}')),
      );
    } else if (cleanCode == 'PRIBITE100') {
      if (_subtotalMinor >= 30000) {
        setState(() {
          _appliedCouponCode = 'PRIBITE100';
          _couponController.text = 'PRIBITE100';
          _recalculateDiscount();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('🎉 Coupon PRIBITE100 applied! Saved ₹100.00')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PRIBITE100 requires minimum subtotal of ₹300.00')),
        );
      }
    } else if (cleanCode == 'FESTIVE20') {
      setState(() {
        _appliedCouponCode = 'FESTIVE20';
        _couponController.text = 'FESTIVE20';
        _recalculateDiscount();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('🎉 Coupon FESTIVE20 applied! Saved ${CurrencyFormatter.formatMinor(_appliedDiscountMinor)}')),
      );
    } else if (cleanCode.isEmpty) {
      setState(() {
        _appliedDiscountMinor = 0;
        _appliedCouponCode = null;
        _couponController.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Coupon removed')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid or expired coupon code')),
      );
    }
  }

  void _showCouponsModal() {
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
                const Text('Available Coupons & Deals', style: AppTypography.titleMedium),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            ..._availableCoupons.map((c) {
              final isApplied = _appliedCouponCode == c['code'];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isApplied ? AppColors.primaryLight : const Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: isApplied ? AppColors.primary : Colors.grey.shade300),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: AppColors.primary),
                                ),
                                child: Text(c['code'] as String,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.primary)),
                              ),
                              const SizedBox(width: 8),
                              Text(c['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(c['description'] as String, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isApplied ? Colors.grey : AppColors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        _applyCoupon(c['code'] as String);
                      },
                      child: Text(isApplied ? 'APPLIED' : 'APPLY', style: const TextStyle(fontSize: 11, color: Colors.white)),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _confirmClearCart() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Cart?'),
        content: const Text('Are you sure you want to remove all items from your cart?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.nonVegRed),
            onPressed: () {
              Navigator.pop(ctx);
              widget.onClearCart?.call();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cart cleared')),
              );
            },
            child: const Text('CLEAR ALL', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _confirmRemoveItem(CartItemModel item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Item?'),
        content: Text('Remove "${item.item.name}" from your order?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('KEEP'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.nonVegRed),
            onPressed: () {
              Navigator.pop(ctx);
              widget.onRemoveItem?.call(item.item.id);
            },
            child: const Text('REMOVE', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _handlePlaceOrder() async {
    if (widget.items.isEmpty) return;

    if (!_meetsMinOrder) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Minimum order value is ${CurrencyFormatter.formatMinor(_minOrderThresholdMinor)}. Please add items worth ${CurrencyFormatter.formatMinor(_minOrderThresholdMinor - _subtotalMinor)} more.'),
        ),
      );
      return;
    }

    if (widget.onProceedToCheckout != null) {
      widget.onProceedToCheckout!(_appliedCouponCode, _appliedDiscountMinor);
      return;
    }

    setState(() => _isPlacingOrder = true);

    try {
      final restaurantId = widget.items.first.item.restaurantId;
      final createResult = await _orderRepo.createOrder(
        restaurantId: restaurantId,
        items: widget.items,
        deliveryAddress: _selectedAddress,
        customerName: 'Demo Customer',
        customerPhone: '+919876543210',
        paymentMethod: _paymentMethod,
        couponCode: _appliedCouponCode,
        deliveryInstructions: _instructionsController.text.trim().isNotEmpty ? _instructionsController.text.trim() : null,
      );

      if (createResult.isSuccess && mounted) {
        final order = createResult.successOrNull!;
        widget.onOrderPlaced(order);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to place order. Please try again.')),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isPlacingOrder = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Your Cart', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: Colors.white,
          elevation: 1,
        ),
        body: EmptyStateWidget(
          title: 'Your Cart is Empty',
          description: 'Explore our top restaurants and add your favourite dishes to get started!',
          icon: Icons.shopping_basket_outlined,
          actionButton: widget.onBrowseMenu != null
              ? AppButton(
                  text: 'BROWSE RESTAURANTS',
                  width: 200,
                  onPressed: widget.onBrowseMenu!,
                )
              : null,
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text('Cart (${widget.items.length} ${widget.items.length == 1 ? "Item" : "Items"})',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined, color: AppColors.nonVegRed),
            tooltip: 'Clear Cart',
            onPressed: _confirmClearCart,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Minimum Order Validation Progress Warning
          if (!_meetsMinOrder) ...[
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.amber.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.info_outline, color: Colors.amber, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Add ${CurrencyFormatter.formatMinor(_minOrderThresholdMinor - _subtotalMinor)} more to reach min. order of ${CurrencyFormatter.formatMinor(_minOrderThresholdMinor)}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.brown),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (_subtotalMinor / _minOrderThresholdMinor).clamp(0.0, 1.0),
                      backgroundColor: Colors.amber.shade100,
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Restaurant Info Header
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.restaurant, color: AppColors.primary, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.restaurant?.name ?? 'Spice Junction Biryani & Curry',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 2),
                      const Text('Delivery in 25-30 mins • Live GPS Tracking',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.vegGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text('OPEN', style: TextStyle(color: AppColors.vegGreen, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Selected Items List
          const Text('ORDER ITEMS', style: AppTypography.bodySmall),
          const SizedBox(height: 8),
          ...widget.items.map((cartItem) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.circle,
                            size: 14,
                            color: cartItem.item.isVeg ? AppColors.vegGreen : AppColors.nonVegRed,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cartItem.item.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  CurrencyFormatter.formatMinor(cartItem.unitPriceMinor),
                                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          // Stepper
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove, size: 14, color: AppColors.primary),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
                                  onPressed: () {
                                    if (cartItem.quantity <= 1) {
                                      _confirmRemoveItem(cartItem);
                                    } else {
                                      widget.onUpdateQuantity?.call(cartItem.item.id, cartItem.quantity - 1);
                                    }
                                  },
                                ),
                                Text('${cartItem.quantity}',
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 12)),
                                IconButton(
                                  icon: const Icon(Icons.add, size: 14, color: AppColors.primary),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
                                  onPressed: () {
                                    widget.onUpdateQuantity?.call(cartItem.item.id, cartItem.quantity + 1);
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            CurrencyFormatter.formatMinor(cartItem.itemTotalMinor),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ],
                      ),
                      // Customization Summary
                      if (cartItem.selectedAddOns.isNotEmpty) ...[
                        const Divider(height: 16),
                        Padding(
                          padding: const EdgeInsets.only(left: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: cartItem.selectedAddOns
                                .map((a) => Text(
                                      '+ ${a.name} (${CurrencyFormatter.formatMinor(a.priceMinor)})',
                                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                    ))
                                .toList(),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              )),
          const SizedBox(height: 12),

          // Coupon / Promo Code Section
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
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
                        Icon(Icons.local_offer, color: AppColors.primary, size: 18),
                        SizedBox(width: 8),
                        Text('Coupons & Offers', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      ],
                    ),
                    GestureDetector(
                      onTap: _showCouponsModal,
                      child: const Text('View All ➔',
                          style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F3F5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: TextField(
                          controller: _couponController,
                          textCapitalization: TextCapitalization.characters,
                          decoration: const InputDecoration(
                            hintText: 'Enter Promo Code',
                            hintStyle: TextStyle(fontSize: 12),
                            prefixIcon: Icon(Icons.confirmation_number_outlined, size: 18),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                      onPressed: () => _applyCoupon(_couponController.text),
                      child: const Text('APPLY', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Delivery Address & Rider Instructions
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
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
                        Icon(Icons.location_on, color: AppColors.primary, size: 18),
                        SizedBox(width: 8),
                        Text('Delivery Address', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      ],
                    ),
                    Text(_selectedAddress.label,
                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 11)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(_selectedAddress.formattedAddress,
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                const Divider(height: 20),
                TextField(
                  controller: _instructionsController,
                  decoration: const InputDecoration(
                    hintText: 'Add instructions for delivery partner (e.g. Leave at door)',
                    hintStyle: TextStyle(fontSize: 11),
                    prefixIcon: Icon(Icons.note_alt_outlined, size: 18),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Payment Method Selector
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Payment Method', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  RadioListTile<PaymentMethod>(
                    value: PaymentMethod.razorpay,
                    groupValue: _paymentMethod,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Online Payment (UPI, Cards, NetBanking)', style: TextStyle(fontSize: 13)),
                    subtitle: const Text('Secured by Razorpay • Instant Refund Guarantee',
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    activeColor: AppColors.primary,
                    onChanged: (val) => setState(() => _paymentMethod = val!),
                  ),
                  RadioListTile<PaymentMethod>(
                    value: PaymentMethod.cod,
                    groupValue: _paymentMethod,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Cash on Delivery (COD)', style: TextStyle(fontSize: 13)),
                    subtitle: const Text('Pay via Cash/UPI on arrival',
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    activeColor: AppColors.primary,
                    onChanged: (val) => setState(() => _paymentMethod = val!),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Bill Details Summary Card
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
                const Text('BILL DETAILS', style: AppTypography.bodySmall),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Item Subtotal', style: TextStyle(fontSize: 13)),
                    Text(CurrencyFormatter.formatMinor(_subtotalMinor), style: const TextStyle(fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Delivery Partner Fee', style: TextStyle(fontSize: 13)),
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
                    const Text('Restaurant GST & Taxes (5%)', style: TextStyle(fontSize: 13)),
                    Text(CurrencyFormatter.formatMinor(_taxMinor), style: const TextStyle(fontSize: 13)),
                  ],
                ),
                if (_appliedDiscountMinor > 0) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Coupon Discount ($_appliedCouponCode)',
                          style: const TextStyle(fontSize: 13, color: AppColors.vegGreen, fontWeight: FontWeight.bold)),
                      Text('- ${CurrencyFormatter.formatMinor(_appliedDiscountMinor)}',
                          style: const TextStyle(fontSize: 13, color: AppColors.vegGreen, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('TO PAY', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    Text(CurrencyFormatter.formatMinor(_grandTotalMinor),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),

      // Sticky Bottom Place Order Bar
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, -2)),
          ],
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('TOTAL PAYABLE',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                  Text(
                    CurrencyFormatter.formatMinor(_grandTotalMinor),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                ],
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _meetsMinOrder ? AppColors.primary : Colors.grey,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: _isPlacingOrder ? null : _handlePlaceOrder,
                child: _isPlacingOrder
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Row(
                        children: [
                          Text('PLACE ORDER', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          SizedBox(width: 6),
                          Icon(Icons.arrow_forward, size: 16),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
