import 'package:test/test.dart';
import 'package:core/core.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formatMinor formats paise into rupees correctly', () {
      expect(CurrencyFormatter.formatMinor(15050), equals('₹150.50'));
      expect(CurrencyFormatter.formatMinor(10000), equals('₹100.00'));
      expect(CurrencyFormatter.formatMinor(0), equals('₹0.00'));
    });

    test('toMinor converts rupees double into paise integer', () {
      expect(CurrencyFormatter.toMinor(150.50), equals(15050));
      expect(CurrencyFormatter.toMinor(99.99), equals(9999));
    });
  });

  group('Validators', () {
    test('validates email addresses correctly', () {
      expect(Validators.isValidEmail('user@example.com'), isTrue);
      expect(Validators.isValidEmail('invalid-email'), isFalse);
    });

    test('validates phone numbers correctly', () {
      expect(Validators.isValidPhone('+919876543210'), isTrue);
      expect(Validators.isValidPhone('9876543210'), isTrue);
      expect(Validators.isValidPhone('123'), isFalse);
    });

    test('validates pincodes correctly', () {
      expect(Validators.isValidPincode('560001'), isTrue);
      expect(Validators.isValidPincode('123'), isFalse);
    });
  });

  group('OrderStatus State Machine', () {
    test('enforces PRD allowed next state transitions', () {
      expect(
        OrderStatus.placed.allowedNextStates,
        equals([OrderStatus.accepted, OrderStatus.cancelled]),
      );
      expect(
        OrderStatus.preparing.allowedNextStates,
        equals([OrderStatus.readyForPickup, OrderStatus.cancelled]),
      );
      expect(
        OrderStatus.onTheWay.allowedNextStates,
        equals([OrderStatus.delivered, OrderStatus.deliveryIssue]),
      );
      expect(OrderStatus.closed.allowedNextStates, isEmpty);
    });
  });

  group('Result', () {
    test('Success returns value in when', () {
      const Result<int, String> result = Success(42);
      expect(result.isSuccess, isTrue);
      expect(
        result.when(onSuccess: (v) => v, onFailure: (e) => 0),
        equals(42),
      );
    });
  });
}
