import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import '../../models/web_cart_model.dart';

class WebCheckoutModal extends StatefulWidget {
  final WebCartModel cart;
  final String deliveryAddress;
  final Function(String address) onAddressChanged;
  final Function(WebCartModel cart, String paymentMethod, String deliveryAddress) onOrderPlaced;

  const WebCheckoutModal({
    super.key,
    required this.cart,
    required this.deliveryAddress,
    required this.onAddressChanged,
    required this.onOrderPlaced,
  });

  static Future<void> show(
    BuildContext context, {
    required WebCartModel cart,
    required String deliveryAddress,
    required Function(String address) onAddressChanged,
    required Function(WebCartModel cart, String paymentMethod, String deliveryAddress) onOrderPlaced,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => WebCheckoutModal(
        cart: cart,
        deliveryAddress: deliveryAddress,
        onAddressChanged: onAddressChanged,
        onOrderPlaced: onOrderPlaced,
      ),
    );
  }

  @override
  State<WebCheckoutModal> createState() => _WebCheckoutModalState();
}

class _WebCheckoutModalState extends State<WebCheckoutModal> {
  final _couponCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _paymentMethod = 'Razorpay'; // 'Razorpay', 'COD', 'Wallet'
  bool _isPlacingOrder = false;

  @override
  void initState() {
    super.initState();
    _addressCtrl.text = widget.deliveryAddress;
    if (widget.cart.couponCode != null) {
      _couponCtrl.text = widget.cart.couponCode!;
    }
  }

  @override
  void dispose() {
    _couponCtrl.dispose();
    _addressCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _applyCoupon() {
    final code = _couponCtrl.text.trim();
    if (code.isEmpty) return;

    setState(() {
      widget.cart.applyCoupon(code);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.cart.discountMinor > 0 ? 'Coupon "$code" applied! Saved ${CurrencyFormatter.formatMinor(widget.cart.discountMinor)}' : 'Invalid coupon code.'),
        backgroundColor: widget.cart.discountMinor > 0 ? AppColors.vegGreen : AppColors.nonVegRed,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _placeOrder() async {
    if (widget.cart.isEmpty) return;

    setState(() => _isPlacingOrder = true);
    await Future.delayed(const Duration(milliseconds: 600));

    if (!mounted) return;
    widget.onOrderPlaced(widget.cart, _paymentMethod, _addressCtrl.text.trim());
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cart = widget.cart;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 620,
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
        padding: const EdgeInsets.all(24),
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
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle),
                      child: const Icon(Icons.shopping_cart_checkout, color: AppColors.primary, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Review & Checkout', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(cart.restaurantName ?? 'Your Cart', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ],
                ),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const Divider(height: 24),

            // Scrollable Content
            Expanded(
              child: cart.isEmpty
                  ? const Center(
                      child: EmptyStateWidget(
                        title: 'Your Web Cart is Empty',
                        description: 'Add mouth-watering dishes from your favorite restaurants to proceed.',
                      ),
                    )
                  : SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Delivery Address Card
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9FAFB),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.place, color: AppColors.primary, size: 16),
                                    SizedBox(width: 6),
                                    Text('DELIVERY ADDRESS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _addressCtrl,
                                  decoration: const InputDecoration(
                                    hintText: 'Enter complete flat, street & landmark address...',
                                    isDense: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // 2. Itemized Cart Items
                          const Text('ORDER ITEMS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                          const SizedBox(height: 8),
                          ...cart.items.map((i) => Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    StatusChip.vegBadge(i.item.isVeg),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '${i.quantity}x ${i.item.name}',
                                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    Text(
                                      CurrencyFormatter.formatMinor(i.totalMinor),
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              )),
                          const Divider(height: 24),

                          // 3. Coupon Code Input
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _couponCtrl,
                                  textCapitalization: TextCapitalization.characters,
                                  decoration: const InputDecoration(
                                    hintText: 'Enter Promo Coupon (e.g. WELCOME50)',
                                    prefixIcon: Icon(Icons.local_offer, size: 16, color: AppColors.primary),
                                    isDense: true,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
                                onPressed: _applyCoupon,
                                child: const Text('APPLY', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.white)),
                              ),
                            ],
                          ),
                          if (cart.discountMinor > 0) ...[
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Coupon "${cart.couponCode}" applied', style: const TextStyle(fontSize: 11, color: AppColors.vegGreen, fontWeight: FontWeight.bold)),
                                InkWell(
                                  onTap: () => setState(() => cart.removeCoupon()),
                                  child: const Text('Remove', style: TextStyle(fontSize: 11, color: AppColors.nonVegRed, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          ],
                          const Divider(height: 24),

                          // 4. Payment Method Selection
                          const Text('SELECT PAYMENT METHOD', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                          const SizedBox(height: 8),
                          RadioListTile<String>(
                            title: const Text('Razorpay Online (UPI, Cards, Netbanking)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            subtitle: const Text('Instant confirmation & digital refund guarantee', style: TextStyle(fontSize: 10)),
                            value: 'Razorpay',
                            groupValue: _paymentMethod,
                            activeColor: AppColors.primary,
                            onChanged: (v) => setState(() => _paymentMethod = v!),
                          ),
                          RadioListTile<String>(
                            title: const Text('Cash on Delivery (COD)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            subtitle: const Text('Pay cash to delivery rider upon doorstep arrival', style: TextStyle(fontSize: 10)),
                            value: 'COD',
                            groupValue: _paymentMethod,
                            activeColor: AppColors.primary,
                            onChanged: (v) => setState(() => _paymentMethod = v!),
                          ),
                          RadioListTile<String>(
                            title: const Text('PriBite Wallet Balance', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            subtitle: const Text('Available Balance: ₹2,500.00', style: TextStyle(fontSize: 10)),
                            value: 'Wallet',
                            groupValue: _paymentMethod,
                            activeColor: AppColors.primary,
                            onChanged: (v) => setState(() => _paymentMethod = v!),
                          ),
                          const Divider(height: 24),

                          // 5. Bill Summary Split
                          const Text('BILL SUMMARY', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                          const SizedBox(height: 8),
                          _buildBillRow('Item Subtotal', CurrencyFormatter.formatMinor(cart.subtotalMinor)),
                          _buildBillRow('Delivery Partner Fee', cart.deliveryFeeMinor == 0 ? 'FREE' : CurrencyFormatter.formatMinor(cart.deliveryFeeMinor), isGreen: cart.deliveryFeeMinor == 0),
                          _buildBillRow('GST & Restaurant Taxes (5%)', CurrencyFormatter.formatMinor(cart.gstTaxMinor)),
                          _buildBillRow('Platform Service Fee', CurrencyFormatter.formatMinor(cart.platformFeeMinor)),
                          _buildBillRow('Restaurant Packaging Charges', CurrencyFormatter.formatMinor(cart.packagingFeeMinor)),
                          if (cart.discountMinor > 0)
                            _buildBillRow('Coupon Discount (${cart.couponCode})', '- ${CurrencyFormatter.formatMinor(cart.discountMinor)}', isGreen: true),
                          const Divider(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('TO PAY', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              Text(CurrencyFormatter.formatMinor(cart.grandTotalMinor), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.primary)),
                            ],
                          ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 16),

            // Place Order Button
            if (!cart.isEmpty)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: _isPlacingOrder ? null : _placeOrder,
                child: _isPlacingOrder
                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(
                        'PLACE ORDER • ${CurrencyFormatter.formatMinor(cart.grandTotalMinor)} ➔',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBillRow(String label, String value, {bool isGreen = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          Text(value, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isGreen ? AppColors.vegGreen : AppColors.textPrimary)),
        ],
      ),
    );
  }
}
