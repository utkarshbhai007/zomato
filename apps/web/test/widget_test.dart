import 'package:flutter_test/flutter_test.dart';
import 'package:customer_web/main.dart';

void main() {
  testWidgets('Customer web platform smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const CustomerWebPlatform());
    expect(find.byType(CustomerWebPlatform), findsOneWidget);
  });
}
