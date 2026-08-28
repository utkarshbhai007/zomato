import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';
import '../../../models/web_cart_model.dart';

class WebHeader extends StatelessWidget {
  final String currentLocation;
  final Function(String location) onLocationChanged;
  final String searchQuery;
  final Function(String query) onSearchChanged;
  final WebCartModel cart;
  final VoidCallback onOpenCart;
  final VoidCallback onOpenAccount;
  final VoidCallback onOpenLegal;
  final VoidCallback onLogoTapped;

  const WebHeader({
    super.key,
    required this.currentLocation,
    required this.onLocationChanged,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.cart,
    required this.onOpenCart,
    required this.onOpenAccount,
    required this.onOpenLegal,
    required this.onLogoTapped,
  });

  void _showLocationPicker(BuildContext context) {
    final locations = [
      'Indiranagar 100ft Road, Bengaluru',
      'Koramangala 4th Block, Bengaluru',
      'HSR Layout Sector 1, Bengaluru',
      'Whitefield Main Road, Bengaluru',
      'MG Road & Brigade, Bengaluru',
      'Connaught Place, New Delhi',
      'Bandra West, Mumbai',
    ];

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.location_on, color: AppColors.primary),
            SizedBox(width: 8),
            Text('Select Delivery Location', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: locations.map((loc) => ListTile(
              leading: const Icon(Icons.place_outlined, size: 20, color: AppColors.textSecondary),
              title: Text(loc, style: const TextStyle(fontSize: 13)),
              trailing: loc == currentLocation ? const Icon(Icons.check_circle, color: AppColors.vegGreen, size: 18) : null,
              onTap: () {
                onLocationChanged(loc);
                Navigator.pop(ctx);
              },
            )).toList(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 750;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1300),
          child: Column(
            children: [
              Row(
                children: [
                  // Brand Logo
                  InkWell(
                    onTap: onLogoTapped,
                    borderRadius: BorderRadius.circular(8),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.delivery_dining, color: AppColors.primary, size: 32),
                        SizedBox(width: 8),
                        Text(
                          'zomato',
                          style: TextStyle(
                            fontFamily: 'Montserrat',
                            color: AppColors.primary,
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),

                  // Location Picker Pill
                  if (!isMobile) ...[
                    InkWell(
                      onTap: () => _showLocationPicker(context),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.place, color: AppColors.primary, size: 16),
                            const SizedBox(width: 4),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 180),
                              child: Text(
                                currentLocation,
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const Icon(Icons.arrow_drop_down, size: 18, color: AppColors.textSecondary),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],

                  // Search Bar (Desktop/Tablet)
                  if (!isMobile)
                    Expanded(
                      child: Container(
                        height: 42,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: TextField(
                          onChanged: onSearchChanged,
                          decoration: InputDecoration(
                            hintText: 'Search for restaurant, cuisine or a dish...',
                            hintStyle: const TextStyle(fontSize: 12),
                            prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textSecondary),
                            suffixIcon: searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear, size: 16),
                                    onPressed: () => onSearchChanged(''),
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(width: 20),

                  // Action Buttons
                  // Legal / Help Link
                  if (!isMobile) ...[
                    TextButton.icon(
                      icon: const Icon(Icons.help_outline, size: 16, color: AppColors.textSecondary),
                      label: const Text('Help & Info', style: TextStyle(fontSize: 12, color: AppColors.textPrimary)),
                      onPressed: onOpenLegal,
                    ),
                    const SizedBox(width: 8),
                  ],

                  // Notification Center Button
                  IconButton(
                    icon: const Badge(
                      label: Text('2'),
                      backgroundColor: AppColors.primary,
                      child: Icon(Icons.notifications_outlined, color: AppColors.textPrimary, size: 20),
                    ),
                    tooltip: 'Notifications',
                    onPressed: () async {
                      final notifRepo = MockNotificationRepository();
                      final res = await notifRepo.getUserNotifications('user_demo');
                      if (context.mounted && res.isSuccess) {
                        NotificationCenterSheet.show(
                          context,
                          notifications: res.successOrNull!,
                          onMarkAsRead: (id) => notifRepo.markAsRead(id),
                          onMarkAllAsRead: () => notifRepo.markAllAsRead('user_demo'),
                          onClearAll: () => notifRepo.clearNotifications('user_demo'),
                        );
                      }
                    },
                  ),
                  const SizedBox(width: 4),

                  // Account / Profile Button
                  TextButton.icon(
                    icon: const Icon(Icons.person_outline, size: 18, color: AppColors.textPrimary),
                    label: Text(isMobile ? '' : 'Account', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                    onPressed: onOpenAccount,
                  ),
                  const SizedBox(width: 8),

                  // Cart Button
                  ElevatedButton.icon(
                    icon: Badge(
                      label: Text('${cart.itemCount}'),
                      isLabelVisible: cart.itemCount > 0,
                      backgroundColor: Colors.white,
                      textColor: AppColors.primary,
                      child: const Icon(Icons.shopping_bag_outlined, size: 18, color: Colors.white),
                    ),
                    label: Text(
                      cart.isEmpty ? 'Cart' : CurrencyFormatter.formatMinor(cart.grandTotalMinor),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: onOpenCart,
                  ),
                ],
              ),

              // Mobile Search Row
              if (isMobile) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    InkWell(
                      onTap: () => _showLocationPicker(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.place, color: AppColors.primary, size: 20),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        height: 38,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: TextField(
                          onChanged: onSearchChanged,
                          decoration: InputDecoration(
                            hintText: 'Search restaurants & dishes...',
                            hintStyle: const TextStyle(fontSize: 11),
                            prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textSecondary),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
