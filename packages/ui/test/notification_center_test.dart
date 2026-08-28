import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';

void main() {
  final testNotifications = [
    NotificationModel(
      id: 'notif_1',
      userId: 'user_1',
      title: 'Order Placed Successfully!',
      body: 'Order #ORD_9912 has been placed at Spice Junction Biryani.',
      eventType: NotificationEventType.newOrder,
      type: 'order',
      isRead: false,
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      actionUrl: '/orders/ORD_9912',
    ),
    NotificationModel(
      id: 'notif_2',
      userId: 'user_1',
      title: 'Super Weekend 50% OFF 🎉',
      body: 'Use code FEAST50 to get flat 50% off.',
      eventType: NotificationEventType.promotionalCampaign,
      type: 'promo',
      isRead: true,
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    NotificationModel(
      id: 'notif_3',
      userId: 'user_1',
      title: 'Payment Credited 💳',
      body: 'Refund of ₹250.00 credited to wallet.',
      eventType: NotificationEventType.paymentSuccessFailure,
      type: 'wallet',
      isRead: false,
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  testWidgets('NotificationCenterSheet renders unread counter, tabs and items', (WidgetTester tester) async {
    String? readId;
    bool markedAll = false;
    NotificationModel? tappedNotif;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: NotificationCenterSheet(
          notifications: testNotifications,
          onMarkAsRead: (id) => readId = id,
          onMarkAllAsRead: () => markedAll = true,
          onNotificationTapped: (n) => tappedNotif = n,
        ),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('2 New'), findsOneWidget);
    expect(find.text('Mark all read'), findsOneWidget);
    expect(find.text('Order Placed Successfully!'), findsOneWidget);
    expect(find.text('Super Weekend 50% OFF 🎉'), findsOneWidget);
    expect(find.text('Payment Credited 💳'), findsOneWidget);

    // Tap Mark all read
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(markedAll, isTrue);

    // Tap notification item
    await tester.tap(find.text('Order Placed Successfully!'));
    await tester.pumpAndSettle();
    expect(readId, equals('notif_1'));
    expect(tappedNotif?.id, equals('notif_1'));

    // Switch to Offers tab
    await tester.tap(find.text('Offers'));
    await tester.pumpAndSettle();

    expect(find.text('Super Weekend 50% OFF 🎉'), findsOneWidget);
  });

  testWidgets('InAppNotificationToast renders toast banner with dismiss action', (WidgetTester tester) async {
    bool dismissed = false;
    bool tapped = false;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: InAppNotificationToast(
          notification: testNotifications.first,
          onTap: () => tapped = true,
          onDismiss: () => dismissed = true,
        ),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.text('Order Placed Successfully!'), findsOneWidget);
    expect(find.textContaining('Order #ORD_9912 has been placed'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(dismissed, isTrue);
  });
}
