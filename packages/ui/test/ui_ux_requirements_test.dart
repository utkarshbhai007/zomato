import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:ui/ui.dart';

void main() {
  group('PRD Section 28: UI/UX & Design System Tests', () {
    testWidgets('1. LoadingStateWidget: Renders progress indicator and descriptive message', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LoadingStateWidget(message: 'Fetching popular restaurants...'),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Fetching popular restaurants...'), findsOneWidget);
    });

    testWidgets('2. SkeletonLoaderWidget: Renders shimmer skeleton items', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SkeletonLoaderWidget(itemCount: 4),
          ),
        ),
      );

      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('3. EmptyStateWidget: Renders icon, title, description, and CTA button', (WidgetTester tester) async {
      bool buttonClicked = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmptyStateWidget(
              title: 'No Orders Found',
              description: 'You haven\'t placed any orders yet.',
              icon: Icons.receipt_long_outlined,
              actionButton: AppButton(
                text: 'Order Food Now',
                onPressed: () {
                  buttonClicked = true;
                },
              ),
            ),
          ),
        ),
      );

      expect(find.text('No Orders Found'), findsOneWidget);
      expect(find.text('You haven\'t placed any orders yet.'), findsOneWidget);
      expect(find.text('Order Food Now'), findsOneWidget);

      await tester.tap(find.text('Order Food Now'));
      await tester.pumpAndSettle();
      expect(buttonClicked, isTrue);
    });

    testWidgets('4. OfflineStateWidget: Renders network disconnect UI and retry action', (WidgetTester tester) async {
      bool retried = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OfflineStateWidget(
              onRetry: () {
                retried = true;
              },
            ),
          ),
        ),
      );

      expect(find.text('No Internet Connection'), findsOneWidget);
      expect(find.text('Retry Connection'), findsOneWidget);

      await tester.tap(find.text('Retry Connection'));
      await tester.pumpAndSettle();
      expect(retried, isTrue);
    });

    testWidgets('5. PermissionDeniedStateWidget: Renders rationale and settings button', (WidgetTester tester) async {
      bool settingsOpened = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PermissionDeniedStateWidget(
              permissionName: 'Location',
              rationale: 'We need your location to show available restaurants and calculate delivery ETA.',
              onOpenSettings: () {
                settingsOpened = true;
              },
            ),
          ),
        ),
      );

      expect(find.text('Location Permission Needed'), findsOneWidget);
      expect(find.textContaining('calculate delivery ETA'), findsOneWidget);
      expect(find.text('Open App Settings'), findsOneWidget);

      await tester.tap(find.text('Open App Settings'));
      await tester.pumpAndSettle();
      expect(settingsOpened, isTrue);
    });

    testWidgets('6. ErrorStateWidget & ErrorSanitizer: Sanitizes raw errors into user-friendly messages', (WidgetTester tester) async {
      // 1. Socket exception sanitized
      const rawSocketError = 'SocketException: OS Error: Connection refused, errno = 111, address = api.pribite.internal';
      final cleanSocketMsg = ErrorSanitizer.toUserFriendlyMessage(rawSocketError);
      expect(cleanSocketMsg, contains('Unable to connect to the server'));
      expect(cleanSocketMsg, isNot(contains('errno = 111')));

      // 2. Permission denied sanitized
      const rawAuthError = 'FirebaseException: permission-denied [code: 403]';
      final cleanAuthMsg = ErrorSanitizer.toUserFriendlyMessage(rawAuthError);
      expect(cleanAuthMsg, contains('You do not have permission'));

      // 3. Render ErrorStateWidget
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorStateWidget(
              error: rawSocketError,
            ),
          ),
        ),
      );

      expect(find.text('Oops! Something Went Wrong'), findsOneWidget);
      expect(find.textContaining('Unable to connect to the server'), findsOneWidget);
    });

    testWidgets('7. ConfirmDestructiveDialog: Renders destructive confirmation modal and handles choices', (WidgetTester tester) async {
      bool? result;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () async {
                  result = await ConfirmDestructiveDialog.show(
                    ctx,
                    title: 'Cancel Active Order?',
                    message: 'Are you sure you want to cancel? A 50% prep fee applies.',
                    confirmText: 'Yes, Cancel',
                    cancelText: 'Keep Order',
                    isDestructive: true,
                  );
                },
                child: const Text('TRIGGER DIALOG'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('TRIGGER DIALOG'));
      await tester.pumpAndSettle();

      expect(find.text('Cancel Active Order?'), findsOneWidget);
      expect(find.text('Yes, Cancel'), findsOneWidget);
      expect(find.text('Keep Order'), findsOneWidget);

      // Tap Yes, Cancel -> returns true
      await tester.tap(find.text('Yes, Cancel'));
      await tester.pumpAndSettle();

      expect(result, isTrue);
    });

    testWidgets('8. ResponsiveHelper: Accurately evaluates mobile, tablet, and desktop breakpoints', (WidgetTester tester) async {
      // 1. Mobile screen (width 400)
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (ctx) {
                final isMob = ResponsiveHelper.isMobile(ctx);
                final cols = ResponsiveHelper.gridColumns(ctx, mobile: 1, tablet: 2, desktop: 4);
                return Text('Mobile: $isMob, Cols: $cols');
              },
            ),
          ),
        ),
      );

      expect(find.text('Mobile: true, Cols: 1'), findsOneWidget);

      // 2. Desktop screen (width 1200)
      tester.view.physicalSize = const Size(1200, 800);
      await tester.pump();

      expect(find.text('Mobile: false, Cols: 4'), findsOneWidget);
    });
  });
}
