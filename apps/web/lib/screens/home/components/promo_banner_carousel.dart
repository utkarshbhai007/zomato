import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:core/core.dart';
import 'package:ui/ui.dart';

class PromoBannerItem {
  final String title;
  final String subtitle;
  final String couponCode;
  final String discountTag;
  final String deepLinkTarget;
  final Color bgStartColor;
  final Color bgEndColor;
  final IconData icon;

  const PromoBannerItem({
    required this.title,
    required this.subtitle,
    required this.couponCode,
    required this.discountTag,
    required this.deepLinkTarget,
    required this.bgStartColor,
    required this.bgEndColor,
    required this.icon,
  });
}

class PromoBannerCarousel extends StatefulWidget {
  final Function(String target) onBannerSelected;

  const PromoBannerCarousel({
    super.key,
    required this.onBannerSelected,
  });

  @override
  State<PromoBannerCarousel> createState() => _PromoBannerCarouselState();
}

class _PromoBannerCarouselState extends State<PromoBannerCarousel> {
  int _activeIdx = 0;

  final List<PromoBannerItem> _banners = const [
    PromoBannerItem(
      title: 'Royal Biryani Feast Festival',
      subtitle: 'Flat 50% OFF up to ₹100 on authentic dum biryani pots',
      couponCode: 'WELCOME50',
      discountTag: '50% OFF',
      deepLinkTarget: 'Biryani',
      bgStartColor: Color(0xFFE23744),
      bgEndColor: Color(0xFF8B0000),
      icon: Icons.rice_bowl,
    ),
    PromoBannerItem(
      title: 'Mega Food Carnival 2026',
      subtitle: 'Flat ₹100 instant cash discount on orders above ₹499',
      couponCode: 'FLAT100',
      discountTag: '₹100 FLAT',
      deepLinkTarget: 'North Indian',
      bgStartColor: Color(0xFF1E3A8A),
      bgEndColor: Color(0xFF1E1B4B),
      icon: Icons.fastfood,
    ),
    PromoBannerItem(
      title: 'Sweet Cravings & Desserts Week',
      subtitle: 'Free delivery on all premium desserts & ice cream tubs',
      couponCode: 'FEAST50',
      discountTag: 'FREE DELIVERY',
      deepLinkTarget: 'Desserts',
      bgStartColor: Color(0xFF047857),
      bgEndColor: Color(0xFF064E3B),
      icon: Icons.icecream,
    ),
  ];

  void _copyCoupon(String code) {
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check, color: Colors.white, size: 16),
            const SizedBox(width: 8),
            Text('Coupon code "$code" copied to clipboard! Paste at checkout.'),
          ],
        ),
        backgroundColor: AppColors.vegGreen,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final banner = _banners[_activeIdx];

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [banner.bgStartColor, banner.bgEndColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: banner.bgStartColor.withOpacity(0.3),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        banner.discountTag,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      banner.title,
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      banner.subtitle,
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        InkWell(
                          onTap: () => _copyCoupon(banner.couponCode),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.copy, size: 14, color: AppColors.primary),
                                const SizedBox(width: 6),
                                Text(
                                  banner.couponCode,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.primary, fontFamily: 'monospace'),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white.withOpacity(0.25),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          ),
                          onPressed: () => widget.onBannerSelected(banner.deepLinkTarget),
                          child: const Text('EXPLORE OFFERS ➔', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Icon(banner.icon, size: 90, color: Colors.white.withOpacity(0.2)),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Indicator dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_banners.length, (idx) {
            final isSel = idx == _activeIdx;
            return InkWell(
              onTap: () => setState(() => _activeIdx = idx),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: isSel ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isSel ? AppColors.primary : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
