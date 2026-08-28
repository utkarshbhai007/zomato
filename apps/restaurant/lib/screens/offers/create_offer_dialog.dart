import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';

class CreateOfferDialog extends StatefulWidget {
  final String restaurantId;
  final Function(OfferModel newOffer) onOfferCreated;

  const CreateOfferDialog({
    super.key,
    required this.restaurantId,
    required this.onOfferCreated,
  });

  static void show(
    BuildContext context, {
    required String restaurantId,
    required Function(OfferModel newOffer) onOfferCreated,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => CreateOfferDialog(
        restaurantId: restaurantId,
        onOfferCreated: onOfferCreated,
      ),
    );
  }

  @override
  State<CreateOfferDialog> createState() => _CreateOfferDialogState();
}

class _CreateOfferDialogState extends State<CreateOfferDialog> {
  final _codeController = TextEditingController();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _valueController = TextEditingController(text: '20');
  final _minOrderController = TextEditingController(text: '249');
  final _maxCapController = TextEditingController(text: '100');

  CouponType _discountType = CouponType.percentage;
  int _validityDays = 30;

  @override
  void dispose() {
    _codeController.dispose();
    _titleController.dispose();
    _descController.dispose();
    _valueController.dispose();
    _minOrderController.dispose();
    _maxCapController.dispose();
    super.dispose();
  }

  void _submitOffer() {
    final code = _codeController.text.trim().toUpperCase();
    final title = _titleController.text.trim();
    final valueStr = _valueController.text.trim();
    if (code.isEmpty || title.isEmpty || valueStr.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter offer code, title, and discount value.')),
      );
      return;
    }

    final int discountVal = int.tryParse(valueStr) ?? 20;
    final double minOrder = double.tryParse(_minOrderController.text.trim()) ?? 0.0;
    final double maxCap = double.tryParse(_maxCapController.text.trim()) ?? 0.0;

    final newOffer = OfferModel(
      id: 'offer_${DateTime.now().millisecondsSinceEpoch}',
      restaurantId: widget.restaurantId,
      code: code,
      title: title,
      description: _descController.text.trim().isNotEmpty
          ? _descController.text.trim()
          : (_discountType == CouponType.percentage
              ? '$discountVal% OFF up to ₹${maxCap.toInt()} on orders above ₹${minOrder.toInt()}'
              : 'Flat ₹$discountVal OFF on orders above ₹${minOrder.toInt()}'),
      fundingType: OfferFundingType.merchantFunded,
      coFundingShare: '100% Merchant Funded',
      discountType: _discountType,
      discountValue: _discountType == CouponType.percentage ? discountVal : (discountVal * 100),
      minOrderValueMinor: (minOrder * 100).toInt(),
      maxDiscountMinor: (maxCap * 100).toInt(),
      validFrom: DateTime.now(),
      validUntil: DateTime.now().add(Duration(days: _validityDays)),
      isActive: true,
      isOptedIn: true,
    );

    Navigator.pop(context);
    widget.onOfferCreated(newOffer);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          top: 20,
          left: 20,
          right: 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Create Restaurant Offer', style: AppTypography.titleMedium),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
              const Divider(),
              const SizedBox(height: 12),

              // Coupon Code & Title
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _codeController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Coupon Code *',
                        hintText: 'e.g. BIRYANI99',
                        prefixIcon: Icon(Icons.local_offer_outlined, size: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Offer Title *',
                        hintText: 'e.g. Weekend Biryani Feast',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Discount Type Selection
              const Text('Discount Type:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('% Percentage Discount', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                      selected: _discountType == CouponType.percentage,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(color: _discountType == CouponType.percentage ? Colors.white : AppColors.textPrimary),
                      onSelected: (sel) {
                        if (sel) setState(() => _discountType = CouponType.percentage);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('₹ Flat Amount Off', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                      selected: _discountType == CouponType.flat,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(color: _discountType == CouponType.flat ? Colors.white : AppColors.textPrimary),
                      onSelected: (sel) {
                        if (sel) setState(() => _discountType = CouponType.flat);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Discount Value & Min Order Threshold
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _valueController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: _discountType == CouponType.percentage ? 'Discount (%) *' : 'Flat Off (₹) *',
                        prefixText: _discountType == CouponType.percentage ? '% ' : '₹ ',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _minOrderController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Min Order Bill (₹)',
                        prefixText: '₹ ',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (_discountType == CouponType.percentage) ...[
                TextField(
                  controller: _maxCapController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Max Discount Cap (₹)',
                    hintText: 'e.g. 100',
                    prefixText: '₹ ',
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Validity duration chips
              const Text('Campaign Validity Duration:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [7, 15, 30, 60].map((days) {
                  final isSel = _validityDays == days;
                  return ChoiceChip(
                    label: Text('$days Days', style: TextStyle(fontSize: 11, color: isSel ? Colors.white : AppColors.textPrimary)),
                    selected: isSel,
                    selectedColor: AppColors.primary,
                    onSelected: (sel) {
                      if (sel) setState(() => _validityDays = days);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: AppColors.primary, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Merchant funded deals are 100% covered by the restaurant to drive new customer acquisition and order volume.',
                        style: TextStyle(fontSize: 11, color: AppColors.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              AppButton(
                text: 'LAUNCH RESTAURANT DEAL ➔',
                onPressed: _submitOffer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
