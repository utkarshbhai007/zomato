import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import '../theme/app_colors.dart';
import 'empty_state.dart';

class NotificationCenterSheet extends StatefulWidget {
  final List<NotificationModel> notifications;
  final Function(String notificationId)? onMarkAsRead;
  final VoidCallback? onMarkAllAsRead;
  final VoidCallback? onClearAll;
  final Function(NotificationModel notification)? onNotificationTapped;

  const NotificationCenterSheet({
    super.key,
    required this.notifications,
    this.onMarkAsRead,
    this.onMarkAllAsRead,
    this.onClearAll,
    this.onNotificationTapped,
  });

  static Future<void> show(
    BuildContext context, {
    required List<NotificationModel> notifications,
    Function(String notificationId)? onMarkAsRead,
    VoidCallback? onMarkAllAsRead,
    VoidCallback? onClearAll,
    Function(NotificationModel notification)? onNotificationTapped,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: NotificationCenterSheet(
          notifications: notifications,
          onMarkAsRead: onMarkAsRead,
          onMarkAllAsRead: onMarkAllAsRead,
          onClearAll: onClearAll,
          onNotificationTapped: onNotificationTapped,
        ),
      ),
    );
  }

  @override
  State<NotificationCenterSheet> createState() => _NotificationCenterSheetState();
}

class _NotificationCenterSheetState extends State<NotificationCenterSheet> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> _tabs = ['All', 'Orders', 'Offers', 'Payments', 'Support'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<NotificationModel> _filterByTab(String tab) {
    if (tab == 'All') return widget.notifications;
    if (tab == 'Orders') {
      return widget.notifications.where((n) => n.type == 'order').toList();
    }
    if (tab == 'Offers') {
      return widget.notifications.where((n) => n.type == 'promo').toList();
    }
    if (tab == 'Payments') {
      return widget.notifications.where((n) => n.type == 'wallet' || n.type == 'payout').toList();
    }
    if (tab == 'Support') {
      return widget.notifications.where((n) => n.type == 'support' || n.type == 'system').toList();
    }
    return widget.notifications;
  }

  IconData _getIconForType(NotificationEventType type, String category) {
    switch (type) {
      case NotificationEventType.newOrder:
        return Icons.restaurant_menu;
      case NotificationEventType.orderAccepted:
      case NotificationEventType.preparingReady:
        return Icons.soup_kitchen;
      case NotificationEventType.riderAssigned:
      case NotificationEventType.newDeliveryJob:
        return Icons.two_wheeler;
      case NotificationEventType.pickupDeliveryStatus:
        return Icons.delivery_dining;
      case NotificationEventType.paymentSuccessFailure:
        return Icons.account_balance_wallet;
      case NotificationEventType.cancellationRefund:
        return Icons.cancel_outlined;
      case NotificationEventType.payoutProcessed:
        return Icons.account_balance;
      case NotificationEventType.promotionalCampaign:
        return Icons.local_offer;
      case NotificationEventType.supportReply:
        return Icons.support_agent;
      default:
        return Icons.notifications;
    }
  }

  Color _getColorForType(NotificationEventType type) {
    switch (type) {
      case NotificationEventType.newOrder:
      case NotificationEventType.promotionalCampaign:
        return AppColors.primary;
      case NotificationEventType.orderAccepted:
      case NotificationEventType.pickupDeliveryStatus:
      case NotificationEventType.payoutProcessed:
        return AppColors.vegGreen;
      case NotificationEventType.paymentSuccessFailure:
      case NotificationEventType.preparingReady:
        return Colors.orange;
      case NotificationEventType.cancellationRefund:
      case NotificationEventType.orderRejected:
        return AppColors.nonVegRed;
      case NotificationEventType.supportReply:
        return Colors.indigo;
      default:
        return AppColors.textPrimary;
    }
  }

  String _formatRelativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = widget.notifications.where((n) => !n.isRead).length;

    return Column(
      children: [
        // Handle bar
        Center(
          child: Container(
            margin: const EdgeInsets.only(top: 10, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),

        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text('Notifications', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 8),
                  if (unreadCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$unreadCount New',
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
              Row(
                children: [
                  if (unreadCount > 0 && widget.onMarkAllAsRead != null)
                    TextButton.icon(
                      icon: const Icon(Icons.done_all, size: 16, color: AppColors.primary),
                      label: const Text('Mark all read', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary)),
                      onPressed: widget.onMarkAllAsRead,
                    ),
                  if (widget.onClearAll != null)
                    IconButton(
                      icon: const Icon(Icons.delete_sweep_outlined, size: 20, color: AppColors.textSecondary),
                      tooltip: 'Clear All',
                      onPressed: widget.onClearAll,
                    ),
                ],
              ),
            ],
          ),
        ),

        // Tabs
        TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          isScrollable: true,
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
        ),
        const Divider(height: 1),

        // Tab Views
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: _tabs.map((tabName) {
              final items = _filterByTab(tabName);

              if (items.isEmpty) {
                return Center(
                  child: EmptyStateWidget(
                    title: 'No $tabName Notifications',
                    description: 'You\'re all caught up with your latest $tabName updates.',
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: items.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, idx) {
                  final notif = items[idx];
                  final iconColor = _getColorForType(notif.eventType);

                  return InkWell(
                    onTap: () {
                      if (!notif.isRead && widget.onMarkAsRead != null) {
                        widget.onMarkAsRead!(notif.id);
                      }
                      if (widget.onNotificationTapped != null) {
                        widget.onNotificationTapped!(notif);
                      }
                    },
                    child: Container(
                      color: notif.isRead ? Colors.transparent : AppColors.primary.withOpacity(0.04),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Icon Badge
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: iconColor.withOpacity(0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(_getIconForType(notif.eventType, notif.type), color: iconColor, size: 20),
                          ),
                          const SizedBox(width: 12),

                          // Text Content
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        notif.title,
                                        style: TextStyle(
                                          fontWeight: notif.isRead ? FontWeight.w600 : FontWeight.bold,
                                          fontSize: 13,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      _formatRelativeTime(notif.timestamp),
                                      style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  notif.body,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: notif.isRead ? AppColors.textSecondary : AppColors.textPrimary,
                                    height: 1.3,
                                  ),
                                ),
                                if (notif.actionUrl != null) ...[
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Text(
                                        'View Details ➔',
                                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: iconColor),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),

                          // Unread Indicator Dot
                          if (!notif.isRead) ...[
                            const SizedBox(width: 8),
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

/// Foreground in-app notification banner toast popup
class InAppNotificationToast extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;

  const InAppNotificationToast({
    super.key,
    required this.notification,
    this.onTap,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: SafeArea(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(color: AppColors.primary.withOpacity(0.3), width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.notifications_active, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(notification.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 2),
                    Text(notification.body, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 16),
                onPressed: onDismiss,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
