import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';

class AdminCouponModel {
  final String id;
  final String code;
  final String description;
  final CouponType type; // percentage or flat
  final int value; // % (e.g. 50) or paise (e.g. 10000 for ₹100)
  final int minOrderValueMinor;
  final int maxDiscountMinor;
  final int globalUsageLimit;
  final int usageCount;
  final int perUserLimit;
  final String applicabilityScope; // 'All Platform', 'Specific Restaurant', 'Category: Biryani'
  final DateTime validFrom;
  final DateTime validUntil;
  final bool isActive;

  const AdminCouponModel({
    required this.id,
    required this.code,
    required this.description,
    required this.type,
    required this.value,
    required this.minOrderValueMinor,
    this.maxDiscountMinor = 12000, // ₹120.00
    this.globalUsageLimit = 1000,
    this.usageCount = 0,
    this.perUserLimit = 1,
    this.applicabilityScope = 'All Platform',
    required this.validFrom,
    required this.validUntil,
    this.isActive = true,
  });
}

class CouponFormModal extends StatefulWidget {
  final AdminCouponModel? coupon;
  final Function(AdminCouponModel saved) onSave;

  const CouponFormModal({
    super.key,
    this.coupon,
    required this.onSave,
  });

  static void show(
    BuildContext context, {
    AdminCouponModel? coupon,
    required Function(AdminCouponModel saved) onSave,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => CouponFormModal(coupon: coupon, onSave: onSave),
    );
  }

  @override
  State<CouponFormModal> createState() => _CouponFormModalState();
}

class _CouponFormModalState extends State<CouponFormModal> {
  late TextEditingController _codeCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _valueCtrl;
  late TextEditingController _minOrderCtrl;
  late TextEditingController _maxDiscountCtrl;
  late TextEditingController _globalLimitCtrl;
  late TextEditingController _perUserLimitCtrl;

  CouponType _type = CouponType.percentage;
  String _applicability = 'All Platform';
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    final c = widget.coupon;
    _codeCtrl = TextEditingController(text: c?.code ?? 'FEAST50');
    _descCtrl = TextEditingController(text: c?.description ?? 'Get 50% OFF on delicious meals');
    _valueCtrl = TextEditingController(text: c != null ? (c.type == CouponType.percentage ? '${c.value}' : '${c.value ~/ 100}') : '50');
    _minOrderCtrl = TextEditingController(text: c != null ? '${c.minOrderValueMinor ~/ 100}' : '299');
    _maxDiscountCtrl = TextEditingController(text: c != null ? '${c.maxDiscountMinor ~/ 100}' : '120');
    _globalLimitCtrl = TextEditingController(text: c != null ? '${c.globalUsageLimit}' : '1000');
    _perUserLimitCtrl = TextEditingController(text: c != null ? '${c.perUserLimit}' : '1');

    if (c != null) {
      _type = c.type;
      _applicability = c.applicabilityScope;
      _isActive = c.isActive;
    }
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _descCtrl.dispose();
    _valueCtrl.dispose();
    _minOrderCtrl.dispose();
    _maxDiscountCtrl.dispose();
    _globalLimitCtrl.dispose();
    _perUserLimitCtrl.dispose();
    super.dispose();
  }

  void _handleSave() {
    final code = _codeCtrl.text.trim().toUpperCase();
    if (code.isEmpty) return;

    final numVal = int.tryParse(_valueCtrl.text.trim()) ?? 0;
    final minOrderVal = (int.tryParse(_minOrderCtrl.text.trim()) ?? 0) * 100;
    final maxDiscVal = (int.tryParse(_maxDiscountCtrl.text.trim()) ?? 0) * 100;
    final globalLimit = int.tryParse(_globalLimitCtrl.text.trim()) ?? 1000;
    final perUser = int.tryParse(_perUserLimitCtrl.text.trim()) ?? 1;

    final finalVal = _type == CouponType.percentage ? numVal : numVal * 100;

    final saved = AdminCouponModel(
      id: widget.coupon?.id ?? 'coupon_${DateTime.now().millisecondsSinceEpoch}',
      code: code,
      description: _descCtrl.text.trim(),
      type: _type,
      value: finalVal,
      minOrderValueMinor: minOrderVal,
      maxDiscountMinor: maxDiscVal,
      globalUsageLimit: globalLimit,
      usageCount: widget.coupon?.usageCount ?? 0,
      perUserLimit: perUser,
      applicabilityScope: _applicability,
      validFrom: widget.coupon?.validFrom ?? DateTime.now(),
      validUntil: widget.coupon?.validUntil ?? DateTime.now().add(const Duration(days: 30)),
      isActive: _isActive,
    );

    widget.onSave(saved);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 580,
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle),
                          child: const Icon(Icons.local_offer, color: AppColors.primary, size: 22),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            widget.coupon == null ? 'Create New Promo Coupon' : 'Edit Coupon: ${_codeCtrl.text}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
              const Divider(height: 20),

              // Code & Description
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('COUPON CODE *', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        TextField(
                          controller: _codeCtrl,
                          textCapitalization: TextCapitalization.characters,
                          decoration: const InputDecoration(hintText: 'e.g. WELCOME50', isDense: true),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('OFFER TITLE / DESCRIPTION *', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        TextField(
                          controller: _descCtrl,
                          decoration: const InputDecoration(hintText: 'e.g. 50% OFF on all Biryani orders', isDense: true),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Discount Type & Value
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('DISCOUNT TYPE *', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        DropdownButtonFormField<CouponType>(
                          value: _type,
                          isExpanded: true,
                          isDense: true,
                          decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                          items: const [
                            DropdownMenuItem(value: CouponType.percentage, child: Text('Percentage (%)', style: TextStyle(fontSize: 11))),
                            DropdownMenuItem(value: CouponType.flat, child: Text('Flat (₹)', style: TextStyle(fontSize: 11))),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _type = val);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_type == CouponType.percentage ? 'DISCOUNT PERCENT (%) *' : 'FLAT AMOUNT (₹) *', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        TextField(
                          controller: _valueCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: _type == CouponType.percentage ? '50' : '100',
                            prefixText: _type == CouponType.percentage ? null : '₹ ',
                            suffixText: _type == CouponType.percentage ? '%' : null,
                            isDense: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // MOV & Max Discount Cap
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('MINIMUM ORDER VALUE (₹) *', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        TextField(
                          controller: _minOrderCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(prefixText: '₹ ', isDense: true),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('MAX DISCOUNT CAP (₹) *', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        TextField(
                          controller: _maxDiscountCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(prefixText: '₹ ', isDense: true),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Usage Limits & Scope
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('TOTAL USAGE LIMIT', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        TextField(
                          controller: _globalLimitCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(hintText: '1000', isDense: true),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('PER-USER LIMIT', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        TextField(
                          controller: _perUserLimitCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(hintText: '1', isDense: true),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('APPLICABILITY SCOPE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        DropdownButtonFormField<String>(
                          value: _applicability,
                          isExpanded: true,
                          isDense: true,
                          decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                          items: const [
                            DropdownMenuItem(value: 'All Platform', child: Text('All Platform', style: TextStyle(fontSize: 11))),
                            DropdownMenuItem(value: 'Spice Junction Biryani', child: Text('Spice Junction', style: TextStyle(fontSize: 11))),
                            DropdownMenuItem(value: 'Category: Biryani', child: Text('Biryani Category', style: TextStyle(fontSize: 11))),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _applicability = val);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Active Switch
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Coupon Status (Active / Live)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                subtitle: const Text('When enabled, eligible customers can apply this code during checkout.', style: TextStyle(fontSize: 11)),
                value: _isActive,
                activeColor: AppColors.vegGreen,
                onChanged: (val) => setState(() => _isActive = val),
              ),
              const SizedBox(height: 16),

              // Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.check, size: 16, color: Colors.white),
                    label: const Text('SAVE COUPON ➔', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)),
                    onPressed: _handleSave,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
