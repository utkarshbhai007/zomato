import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'coupon_form_modal.dart';
import 'banner_form_modal.dart';

class MarketingManagementScreen extends StatefulWidget {
  const MarketingManagementScreen({super.key});

  @override
  State<MarketingManagementScreen> createState() => _MarketingManagementScreenState();
}

class _MarketingManagementScreenState extends State<MarketingManagementScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';

  final List<AdminCouponModel> _coupons = [
    AdminCouponModel(
      id: 'c_01',
      code: 'WELCOME50',
      description: '50% OFF up to ₹100 on your first food order',
      type: CouponType.percentage,
      value: 50,
      minOrderValueMinor: 19900,
      maxDiscountMinor: 10000,
      globalUsageLimit: 5000,
      usageCount: 1420,
      perUserLimit: 1,
      applicabilityScope: 'All Platform',
      validFrom: DateTime.now().subtract(const Duration(days: 30)),
      validUntil: DateTime.now().add(const Duration(days: 60)),
      isActive: true,
    ),
    AdminCouponModel(
      id: 'c_02',
      code: 'PRIBITEFEAST',
      description: 'Flat ₹150 OFF on grand party orders above ₹799',
      type: CouponType.flat,
      value: 15000, // ₹150.00
      minOrderValueMinor: 79900,
      maxDiscountMinor: 15000,
      globalUsageLimit: 2000,
      usageCount: 680,
      perUserLimit: 2,
      applicabilityScope: 'All Platform',
      validFrom: DateTime.now().subtract(const Duration(days: 10)),
      validUntil: DateTime.now().add(const Duration(days: 20)),
      isActive: true,
    ),
    AdminCouponModel(
      id: 'c_03',
      code: 'BIRYANI50',
      description: 'Exclusive 50% discount on Spice Junction Biryani',
      type: CouponType.percentage,
      value: 50,
      minOrderValueMinor: 24900,
      maxDiscountMinor: 12000,
      globalUsageLimit: 500,
      usageCount: 310,
      perUserLimit: 1,
      applicabilityScope: 'Spice Junction Biryani',
      validFrom: DateTime.now().subtract(const Duration(days: 5)),
      validUntil: DateTime.now().add(const Duration(days: 15)),
      isActive: true,
    ),
    AdminCouponModel(
      id: 'c_04',
      code: 'FLASH100',
      description: 'Weekend midnight flash sale discount',
      type: CouponType.flat,
      value: 10000,
      minOrderValueMinor: 39900,
      maxDiscountMinor: 10000,
      globalUsageLimit: 300,
      usageCount: 300,
      perUserLimit: 1,
      applicabilityScope: 'All Platform',
      validFrom: DateTime.now().subtract(const Duration(days: 20)),
      validUntil: DateTime.now().subtract(const Duration(days: 1)),
      isActive: false,
    ),
  ];

  final List<AdminBannerModel> _banners = [
    AdminBannerModel(
      id: 'b_01',
      title: 'Royal Biryani Festival',
      subtitle: 'Up to 50% OFF on Top Handi Biryanis • Free Delivery',
      imageUrl: 'https://images.unsplash.com/photo-1589302168068-964664d93dc0?w=600',
      deepLinkType: 'category',
      deepLinkTarget: 'biryani',
      priority: 1,
      validFrom: DateTime.now().subtract(const Duration(days: 5)),
      validUntil: DateTime.now().add(const Duration(days: 25)),
      isActive: true,
    ),
    AdminBannerModel(
      id: 'b_02',
      title: 'Spice Junction Biryani Specials',
      subtitle: 'Award-winning Hyderabadi Dum Biryanis delivered hot',
      imageUrl: 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=600',
      deepLinkType: 'restaurant',
      deepLinkTarget: 'rest_01',
      priority: 2,
      validFrom: DateTime.now().subtract(const Duration(days: 2)),
      validUntil: DateTime.now().add(const Duration(days: 28)),
      isActive: true,
    ),
    AdminBannerModel(
      id: 'b_03',
      title: 'Weekend Dessert & Shakes Carnival',
      subtitle: 'Sweet cravings sorted with Buy 1 Get 1 Free',
      imageUrl: 'https://images.unsplash.com/photo-1551024709-8f23befc6f87?w=600',
      deepLinkType: 'category',
      deepLinkTarget: 'desserts',
      priority: 3,
      validFrom: DateTime.now().subtract(const Duration(days: 10)),
      validUntil: DateTime.now().add(const Duration(days: 20)),
      isActive: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeCoupons = _coupons.where((c) => c.isActive).length;
    final totalRedemptions = _coupons.fold<int>(0, (sum, c) => sum + c.usageCount);
    final activeBanners = _banners.where((b) => b.isActive).length;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Header
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('MARKETING, COUPONS & PROMOTIONAL BANNERS', style: AppTypography.displayLarge),
                SizedBox(height: 2),
                Text('Drive customer acquisition, campaign discounts, and homepage carousel experiences', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Marketing KPI Strip
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              Expanded(child: _buildMetricItem('Active Promo Coupons', '$activeCoupons Active', AppColors.primary)),
              Expanded(child: _buildMetricItem('Total Redemptions', '$totalRedemptions Used', AppColors.vegGreen)),
              Expanded(child: _buildMetricItem('Discount Distributed', '₹ 98,400.00', Colors.blue.shade700)),
              Expanded(child: _buildMetricItem('Live App Banners', '$activeBanners Slides', Colors.purple.shade700)),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Tab Navigation Bar
        TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: [
            Tab(text: 'Coupons & Promo Codes (${_coupons.length})'),
            Tab(text: 'Home-Page Banner Campaigns (${_banners.length})'),
          ],
        ),
        const SizedBox(height: 16),

        // Tab Views
        SizedBox(
          height: 600,
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildCouponsTab(),
              _buildBannersTab(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCouponsTab() {
    final filtered = _coupons.where((c) {
      final q = _searchQuery.toLowerCase();
      return c.code.toLowerCase().contains(q) || c.description.toLowerCase().contains(q);
    }).toList();

    return ListView(
      children: [
        // Action Bar
        Row(
          children: [
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search promo code or offer title...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                ),
                onChanged: (val) => setState(() => _searchQuery = val),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.add, size: 16, color: Colors.white),
              label: const Text('CREATE NEW COUPON', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
              onPressed: () {
                CouponFormModal.show(
                  context,
                  onSave: (newCoupon) {
                    setState(() => _coupons.insert(0, newCoupon));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Coupon "${newCoupon.code}" created successfully!')),
                    );
                  },
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Coupons List
        ...filtered.map((c) {
          final isPercent = c.type == CouponType.percentage;
          final discountStr = isPercent ? '${c.value}% OFF (Max ${CurrencyFormatter.formatMinor(c.maxDiscountMinor)})' : 'Flat ${CurrencyFormatter.formatMinor(c.value)} OFF';

          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.local_offer, color: AppColors.primary, size: 22),
                  ),
                  const SizedBox(width: 14),

                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(c.code, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary, letterSpacing: 0.5)),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: AppColors.vegGreen.withOpacity(0.12), borderRadius: BorderRadius.circular(4)),
                              child: Text(discountStr, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.vegGreen)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(c.description, style: const TextStyle(fontSize: 11, color: AppColors.textPrimary)),
                        const SizedBox(height: 2),
                        Text('Min Order: ${CurrencyFormatter.formatMinor(c.minOrderValueMinor)} • Scope: ${c.applicabilityScope} • Usage: ${c.usageCount}/${c.globalUsageLimit}', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),

                  // Active Switch
                  Switch(
                    value: c.isActive,
                    activeColor: AppColors.vegGreen,
                    onChanged: (val) {
                      setState(() {
                        final idx = _coupons.indexOf(c);
                        _coupons[idx] = AdminCouponModel(
                          id: c.id,
                          code: c.code,
                          description: c.description,
                          type: c.type,
                          value: c.value,
                          minOrderValueMinor: c.minOrderValueMinor,
                          maxDiscountMinor: c.maxDiscountMinor,
                          globalUsageLimit: c.globalUsageLimit,
                          usageCount: c.usageCount,
                          perUserLimit: c.perUserLimit,
                          applicabilityScope: c.applicabilityScope,
                          validFrom: c.validFrom,
                          validUntil: c.validUntil,
                          isActive: val,
                        );
                      });
                    },
                  ),

                  // Edit Button
                  IconButton(
                    icon: const Icon(Icons.edit, size: 18, color: AppColors.textSecondary),
                    onPressed: () {
                      CouponFormModal.show(
                        context,
                        coupon: c,
                        onSave: (updated) {
                          setState(() {
                            final idx = _coupons.indexWhere((item) => item.id == updated.id);
                            if (idx != -1) _coupons[idx] = updated;
                          });
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildBannersTab() {
    return ListView(
      children: [
        // Action Bar
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('HOMEPAGE PROMOTIONAL SLIDES', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            ElevatedButton.icon(
              icon: const Icon(Icons.add, size: 16, color: Colors.white),
              label: const Text('CREATE BANNER CAMPAIGN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
              onPressed: () {
                BannerFormModal.show(
                  context,
                  onSave: (newBanner) {
                    setState(() => _banners.insert(0, newBanner));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Banner campaign "${newBanner.title}" created!')),
                    );
                  },
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Banner Cards
        ..._banners.map((b) {
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 70,
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.image, color: AppColors.primary, size: 28),
                  ),
                  const SizedBox(width: 14),

                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(b.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(4)),
                              child: Text('Priority #${b.priority}', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.blue.shade800)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(b.subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        const SizedBox(height: 2),
                        Text('Deep-Link: ${b.deepLinkType.toUpperCase()} ➔ ${b.deepLinkTarget}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.indigo)),
                      ],
                    ),
                  ),

                  // Active Switch
                  Switch(
                    value: b.isActive,
                    activeColor: AppColors.vegGreen,
                    onChanged: (val) {
                      setState(() {
                        final idx = _banners.indexOf(b);
                        _banners[idx] = AdminBannerModel(
                          id: b.id,
                          title: b.title,
                          subtitle: b.subtitle,
                          imageUrl: b.imageUrl,
                          deepLinkType: b.deepLinkType,
                          deepLinkTarget: b.deepLinkTarget,
                          priority: b.priority,
                          validFrom: b.validFrom,
                          validUntil: b.validUntil,
                          isActive: val,
                        );
                      });
                    },
                  ),

                  // Edit Button
                  IconButton(
                    icon: const Icon(Icons.edit, size: 18, color: AppColors.textSecondary),
                    onPressed: () {
                      BannerFormModal.show(
                        context,
                        banner: b,
                        onSave: (updated) {
                          setState(() {
                            final idx = _banners.indexWhere((item) => item.id == updated.id);
                            if (idx != -1) _banners[idx] = updated;
                          });
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildMetricItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
      ],
    );
  }
}
