import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'create_offer_dialog.dart';

class OffersManagementScreen extends StatefulWidget {
  final String restaurantId;

  const OffersManagementScreen({
    super.key,
    this.restaurantId = 'rest_1',
  });

  @override
  State<OffersManagementScreen> createState() => _OffersManagementScreenState();
}

class _OffersManagementScreenState extends State<OffersManagementScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<OfferModel> _adminCampaigns = [
    OfferModel(
      id: 'camp_welcome50',
      restaurantId: 'platform_all',
      code: 'WELCOME50',
      title: 'Welcome 50% OFF Fiesta',
      description: '50% OFF up to ₹100 for new customers on PriBite',
      fundingType: OfferFundingType.coFunded,
      coFundingShare: '50% PriBite / 50% Partner',
      discountType: CouponType.percentage,
      discountValue: 50,
      minOrderValueMinor: 19900,
      maxDiscountMinor: 10000,
      validFrom: DateTime(2026, 1, 1),
      validUntil: DateTime(2026, 12, 31),
      isActive: true,
      isOptedIn: true,
      redemptionCount: 184,
      totalSalesMinor: 5888000,
      totalDiscountMinor: 920000,
    ),
    OfferModel(
      id: 'camp_pribitegold',
      restaurantId: 'platform_all',
      code: 'PRIBITEGOLD',
      title: 'Gold Free Delivery Rush',
      description: 'Free delivery on all orders above ₹199 for Gold members',
      fundingType: OfferFundingType.platformFunded,
      coFundingShare: '100% Platform Funded by PriBite',
      discountType: CouponType.flat,
      discountValue: 4000,
      minOrderValueMinor: 19900,
      maxDiscountMinor: 4000,
      validFrom: DateTime(2026, 1, 1),
      validUntil: DateTime(2026, 12, 31),
      isActive: true,
      isOptedIn: true,
      redemptionCount: 96,
      totalSalesMinor: 3840000,
      totalDiscountMinor: 384000,
    ),
    OfferModel(
      id: 'camp_rainydeal',
      restaurantId: 'platform_all',
      code: 'MONSOON75',
      title: 'Monsoon Special Delight',
      description: 'Flat ₹75 OFF on all warm curries and biryanis',
      fundingType: OfferFundingType.coFunded,
      coFundingShare: '50% PriBite / 50% Partner',
      discountType: CouponType.flat,
      discountValue: 7500,
      minOrderValueMinor: 34900,
      maxDiscountMinor: 7500,
      validFrom: DateTime(2026, 6, 1),
      validUntil: DateTime(2026, 9, 30),
      isActive: true,
      isOptedIn: false,
      redemptionCount: 42,
      totalSalesMinor: 1680000,
      totalDiscountMinor: 315000,
    ),
  ];

  final List<OfferModel> _restaurantOffers = [
    OfferModel(
      id: 'rest_offer_1',
      restaurantId: 'rest_1',
      code: 'BIRYANI99',
      title: 'Royal Biryani Special Deal',
      description: 'Flat ₹99 OFF on Family Pack Chicken Dum Biryani',
      fundingType: OfferFundingType.merchantFunded,
      coFundingShare: '100% Merchant Funded',
      discountType: CouponType.flat,
      discountValue: 9900,
      minOrderValueMinor: 49900,
      maxDiscountMinor: 9900,
      validFrom: DateTime(2026, 8, 1),
      validUntil: DateTime(2026, 8, 31),
      isActive: true,
      isOptedIn: true,
      redemptionCount: 62,
      totalSalesMinor: 3720000,
      totalDiscountMinor: 613800,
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

  void _openCreateOfferModal() {
    CreateOfferDialog.show(
      context,
      restaurantId: widget.restaurantId,
      onOfferCreated: (newOffer) {
        setState(() => _restaurantOffers.add(newOffer));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Offer ${newOffer.code} created and published to customers!')),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Total Marketing KPIs
    final allOffers = [..._adminCampaigns.where((c) => c.isOptedIn), ..._restaurantOffers.where((r) => r.isActive)];
    final int totalRedemptions = allOffers.fold(0, (sum, o) => sum + o.redemptionCount);
    final int totalSalesMinor = allOffers.fold(0, (sum, o) => sum + o.totalSalesMinor);
    final int totalDiscountMinor = allOffers.fold(0, (sum, o) => sum + o.totalDiscountMinor);
    final double overallRoi = totalDiscountMinor > 0 ? (totalSalesMinor / totalDiscountMinor) : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Offers & Marketing Suite', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: Colors.white,
        elevation: 1,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Active Campaigns & Deals'),
            Tab(text: 'Performance & ROI'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Active Campaigns & Deals
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Section 1: Admin Platform Campaigns
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('ADMIN PLATFORM CAMPAIGNS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(4)),
                    child: const Text('PriBite Co-Funded', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ..._adminCampaigns.map((camp) => _buildCampaignCard(camp, isPlatform: true)),
              const SizedBox(height: 20),

              // Section 2: Restaurant-Specific Deals
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('RESTAURANT CUSTOM DEALS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                    icon: const Icon(Icons.add, size: 16, color: Colors.white),
                    label: const Text('NEW DEAL', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                    onPressed: _openCreateOfferModal,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_restaurantOffers.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: Text('No custom restaurant deals running. Create one to boost sales!', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    ),
                  ),
                )
              else
                ..._restaurantOffers.map((deal) => _buildCampaignCard(deal, isPlatform: false)),
            ],
          ),

          // Tab 2: Marketing Performance Analytics
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('MARKETING PERFORMANCE & ROI OVERVIEW', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildMetricCard('Total Redemptions', '$totalRedemptions orders', AppColors.primary)),
                  const SizedBox(width: 10),
                  Expanded(child: _buildMetricCard('Gross Sales Driven', CurrencyFormatter.formatMinor(totalSalesMinor), AppColors.vegGreen)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _buildMetricCard('Discount Funded', CurrencyFormatter.formatMinor(totalDiscountMinor), Colors.orange)),
                  const SizedBox(width: 10),
                  Expanded(child: _buildMetricCard('Return on Ad Spend', '${overallRoi.toStringAsFixed(1)}x ROI', Colors.purple)),
                ],
              ),
              const SizedBox(height: 20),

              const Text('CAMPAIGN-BY-CAMPAIGN BREAKDOWN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              ...allOffers.map((o) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(o.code, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary)),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: Colors.purple.shade50, borderRadius: BorderRadius.circular(4)),
                                child: Text('${o.roiMultiplier.toStringAsFixed(1)}x ROI', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.purple.shade800)),
                              ),
                            ],
                          ),
                          Text(o.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          const Divider(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Orders: ${o.redemptionCount}', style: const TextStyle(fontSize: 11)),
                              Text('Sales: ${CurrencyFormatter.formatMinor(o.totalSalesMinor)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.vegGreen)),
                              Text('Discount: ${CurrencyFormatter.formatMinor(o.totalDiscountMinor)}', style: const TextStyle(fontSize: 11, color: AppColors.nonVegRed)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('CREATE OFFER', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: _openCreateOfferModal,
      ),
    );
  }

  Widget _buildCampaignCard(OfferModel camp, {required bool isPlatform}) {
    final bool isEnabled = isPlatform ? camp.isOptedIn : camp.isActive;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.primary.withOpacity(0.4)),
                      ),
                      child: Text(camp.code, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      camp.discountType == CouponType.percentage ? '${camp.discountValue}% OFF' : 'Flat ₹${(camp.discountValue / 100).toInt()} OFF',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ],
                ),
                Switch(
                  value: isEnabled,
                  activeColor: AppColors.vegGreen,
                  onChanged: (val) {
                    setState(() {
                      if (isPlatform) {
                        final idx = _adminCampaigns.indexOf(camp);
                        _adminCampaigns[idx] = OfferModel(
                          id: camp.id,
                          restaurantId: camp.restaurantId,
                          code: camp.code,
                          title: camp.title,
                          description: camp.description,
                          fundingType: camp.fundingType,
                          coFundingShare: camp.coFundingShare,
                          discountType: camp.discountType,
                          discountValue: camp.discountValue,
                          minOrderValueMinor: camp.minOrderValueMinor,
                          maxDiscountMinor: camp.maxDiscountMinor,
                          validFrom: camp.validFrom,
                          validUntil: camp.validUntil,
                          isActive: camp.isActive,
                          isOptedIn: val,
                          redemptionCount: camp.redemptionCount,
                          totalSalesMinor: camp.totalSalesMinor,
                          totalDiscountMinor: camp.totalDiscountMinor,
                        );
                      } else {
                        final idx = _restaurantOffers.indexOf(camp);
                        _restaurantOffers[idx] = OfferModel(
                          id: camp.id,
                          restaurantId: camp.restaurantId,
                          code: camp.code,
                          title: camp.title,
                          description: camp.description,
                          fundingType: camp.fundingType,
                          coFundingShare: camp.coFundingShare,
                          discountType: camp.discountType,
                          discountValue: camp.discountValue,
                          minOrderValueMinor: camp.minOrderValueMinor,
                          maxDiscountMinor: camp.maxDiscountMinor,
                          validFrom: camp.validFrom,
                          validUntil: camp.validUntil,
                          isActive: val,
                          isOptedIn: camp.isOptedIn,
                          redemptionCount: camp.redemptionCount,
                          totalSalesMinor: camp.totalSalesMinor,
                          totalDiscountMinor: camp.totalDiscountMinor,
                        );
                      }
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${camp.code} is now ${val ? "ACTIVE" : "PAUSED"} for customers')),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(camp.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 2),
            Text(camp.description, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            Text('Funding: ${camp.coFundingShare}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.teal)),
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Min Order: ${CurrencyFormatter.formatMinor(camp.minOrderValueMinor)}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                Text('Valid till: ${camp.validUntil.toLocal().toString().split(" ")[0]}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isEnabled ? AppColors.vegGreen.withOpacity(0.1) : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    isEnabled ? 'LIVE' : 'PAUSED',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isEnabled ? AppColors.vegGreen : Colors.grey.shade700),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
