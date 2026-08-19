import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/main.dart';

void main() {
  testWidgets('Admin web smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const AdminWebDashboard());
    expect(find.byType(AdminWebDashboard), findsOneWidget);
  });
}
