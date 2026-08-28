import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:firebase/firebase.dart';

void main() {
  group('PRD Section 18: Order State Machine Transitions & Validation Engine', () {
    late CloudFunctionsService cloudFunctions;

    setUp(() {
      cloudFunctions = MockCloudFunctionsService();
    });

    test('1. PLACED state transitions: permits accepted and cancelled, rejects others', () async {
      final orderRes = await cloudFunctions.createOrder(
        restaurantId: 'rest_01',
        items: [
          {'itemId': 'item_1', 'priceMinor': 20000, 'quantity': 1},
        ],
        deliveryAddress: {'formattedAddress': 'MG Road, Bengaluru'},
      );
      final orderId = orderRes.successOrNull!['id'] as String;

      // Illegal jumps from placed
      final illegalJump1 = await cloudFunctions.updateOrderStatus(orderId: orderId, nextStatus: OrderStatus.preparing);
      expect(illegalJump1.isFailure, isTrue);

      final illegalJump2 = await cloudFunctions.updateOrderStatus(orderId: orderId, nextStatus: OrderStatus.delivered);
      expect(illegalJump2.isFailure, isTrue);

      // Valid transition to accepted
      final validAccepted = await cloudFunctions.updateOrderStatus(orderId: orderId, nextStatus: OrderStatus.accepted);
      expect(validAccepted.isSuccess, isTrue);
      expect(validAccepted.successOrNull!['newStatus'], equals('accepted'));
    });

    test('2. ACCEPTED state transitions: permits preparing and cancelled, rejects jumps', () async {
      final orderRes = await cloudFunctions.createOrder(
        restaurantId: 'rest_01',
        items: [
          {'itemId': 'item_1', 'priceMinor': 20000, 'quantity': 1},
        ],
        deliveryAddress: {'formattedAddress': 'MG Road, Bengaluru'},
      );
      final orderId = orderRes.successOrNull!['id'] as String;
      await cloudFunctions.updateOrderStatus(orderId: orderId, nextStatus: OrderStatus.accepted);

      // Illegal jumps from accepted
      final illegalJump = await cloudFunctions.updateOrderStatus(orderId: orderId, nextStatus: OrderStatus.onTheWay);
      expect(illegalJump.isFailure, isTrue);

      // Valid transition to preparing
      final validPrep = await cloudFunctions.updateOrderStatus(orderId: orderId, nextStatus: OrderStatus.preparing);
      expect(validPrep.isSuccess, isTrue);
      expect(validPrep.successOrNull!['newStatus'], equals('preparing'));
    });

    test('3. PREPARING state transitions: permits readyForPickup and cancelled', () async {
      final orderRes = await cloudFunctions.createOrder(
        restaurantId: 'rest_01',
        items: [
          {'itemId': 'item_1', 'priceMinor': 20000, 'quantity': 1},
        ],
        deliveryAddress: {'formattedAddress': 'MG Road, Bengaluru'},
      );
      final orderId = orderRes.successOrNull!['id'] as String;
      await cloudFunctions.updateOrderStatus(orderId: orderId, nextStatus: OrderStatus.accepted);
      await cloudFunctions.updateOrderStatus(orderId: orderId, nextStatus: OrderStatus.preparing);

      // Valid transition to readyForPickup
      final validReady = await cloudFunctions.updateOrderStatus(orderId: orderId, nextStatus: OrderStatus.readyForPickup);
      expect(validReady.isSuccess, isTrue);
      expect(validReady.successOrNull!['newStatus'], equals('readyForPickup'));
    });

    test('4. READY_FOR_PICKUP & RIDER_ASSIGNED transitions', () async {
      final orderRes = await cloudFunctions.createOrder(
        restaurantId: 'rest_01',
        items: [
          {'itemId': 'item_1', 'priceMinor': 20000, 'quantity': 1},
        ],
        deliveryAddress: {'formattedAddress': 'MG Road, Bengaluru'},
      );
      final orderId = orderRes.successOrNull!['id'] as String;
      await cloudFunctions.updateOrderStatus(orderId: orderId, nextStatus: OrderStatus.accepted);
      await cloudFunctions.updateOrderStatus(orderId: orderId, nextStatus: OrderStatus.preparing);
      await cloudFunctions.updateOrderStatus(orderId: orderId, nextStatus: OrderStatus.readyForPickup);

      // Transition to riderAssigned
      final validAssigned = await cloudFunctions.updateOrderStatus(orderId: orderId, nextStatus: OrderStatus.riderAssigned);
      expect(validAssigned.isSuccess, isTrue);

      // Transition to pickedUp
      final validPicked = await cloudFunctions.updateOrderStatus(orderId: orderId, nextStatus: OrderStatus.pickedUp);
      expect(validPicked.isSuccess, isTrue);
    });

    test('5. PICKED_UP to ON_THE_WAY and ON_THE_WAY to DELIVERED / DELIVERY_ISSUE', () async {
      final orderRes = await cloudFunctions.createOrder(
        restaurantId: 'rest_01',
        items: [
          {'itemId': 'item_1', 'priceMinor': 20000, 'quantity': 1},
        ],
        deliveryAddress: {'formattedAddress': 'MG Road, Bengaluru'},
      );
      final orderId = orderRes.successOrNull!['id'] as String;
      await cloudFunctions.updateOrderStatus(orderId: orderId, nextStatus: OrderStatus.accepted);
      await cloudFunctions.updateOrderStatus(orderId: orderId, nextStatus: OrderStatus.preparing);
      await cloudFunctions.updateOrderStatus(orderId: orderId, nextStatus: OrderStatus.readyForPickup);
      await cloudFunctions.updateOrderStatus(orderId: orderId, nextStatus: OrderStatus.riderAssigned);
      await cloudFunctions.updateOrderStatus(orderId: orderId, nextStatus: OrderStatus.pickedUp);

      // PickedUp can only go to onTheWay
      final validOnTheWay = await cloudFunctions.updateOrderStatus(orderId: orderId, nextStatus: OrderStatus.onTheWay);
      expect(validOnTheWay.isSuccess, isTrue);

      // onTheWay can go to deliveryIssue or delivered
      final validIssue = await cloudFunctions.updateOrderStatus(orderId: orderId, nextStatus: OrderStatus.deliveryIssue);
      expect(validIssue.isSuccess, isTrue);

      // deliveryIssue can be resolved to delivered
      final resolvedDelivered = await cloudFunctions.updateOrderStatus(orderId: orderId, nextStatus: OrderStatus.delivered);
      expect(resolvedDelivered.isSuccess, isTrue);
    });

    test('6. DELIVERED and CANCELLED terminal transitions to CLOSED', () async {
      final orderRes = await cloudFunctions.createOrder(
        restaurantId: 'rest_01',
        items: [
          {'itemId': 'item_1', 'priceMinor': 20000, 'quantity': 1},
        ],
        deliveryAddress: {'formattedAddress': 'MG Road, Bengaluru'},
      );
      final orderId = orderRes.successOrNull!['id'] as String;

      // Cancel at placed state
      final cancelledRes = await cloudFunctions.updateOrderStatus(
        orderId: orderId,
        nextStatus: OrderStatus.cancelled,
        cancellationReason: 'Customer requested cancellation',
      );
      expect(cancelledRes.isSuccess, isTrue);

      // Cancelled can transition to closed
      final closedRes = await cloudFunctions.updateOrderStatus(orderId: orderId, nextStatus: OrderStatus.closed);
      expect(closedRes.isSuccess, isTrue);

      // Closed is terminal - no further transitions permitted
      final reOpenRes = await cloudFunctions.updateOrderStatus(orderId: orderId, nextStatus: OrderStatus.placed);
      expect(reOpenRes.isFailure, isTrue);
    });

    test('7. Core Domain Enum canTransitionTo unit validation', () {
      expect(OrderStatus.placed.canTransitionTo(OrderStatus.accepted), isTrue);
      expect(OrderStatus.placed.canTransitionTo(OrderStatus.cancelled), isTrue);
      expect(OrderStatus.placed.canTransitionTo(OrderStatus.delivered), isFalse);

      expect(OrderStatus.accepted.canTransitionTo(OrderStatus.preparing), isTrue);
      expect(OrderStatus.accepted.canTransitionTo(OrderStatus.cancelled), isTrue);

      expect(OrderStatus.preparing.canTransitionTo(OrderStatus.readyForPickup), isTrue);
      expect(OrderStatus.preparing.canTransitionTo(OrderStatus.cancelled), isTrue);

      expect(OrderStatus.readyForPickup.canTransitionTo(OrderStatus.riderAssigned), isTrue);
      expect(OrderStatus.readyForPickup.canTransitionTo(OrderStatus.cancelled), isTrue);

      expect(OrderStatus.riderAssigned.canTransitionTo(OrderStatus.pickedUp), isTrue);
      expect(OrderStatus.riderAssigned.canTransitionTo(OrderStatus.cancelled), isTrue);

      expect(OrderStatus.pickedUp.canTransitionTo(OrderStatus.onTheWay), isTrue);
      expect(OrderStatus.pickedUp.canTransitionTo(OrderStatus.delivered), isFalse);

      expect(OrderStatus.onTheWay.canTransitionTo(OrderStatus.delivered), isTrue);
      expect(OrderStatus.onTheWay.canTransitionTo(OrderStatus.deliveryIssue), isTrue);

      expect(OrderStatus.deliveryIssue.canTransitionTo(OrderStatus.delivered), isTrue);
      expect(OrderStatus.deliveryIssue.canTransitionTo(OrderStatus.cancelled), isTrue);
      expect(OrderStatus.deliveryIssue.canTransitionTo(OrderStatus.closed), isTrue);

      expect(OrderStatus.delivered.canTransitionTo(OrderStatus.closed), isTrue);
      expect(OrderStatus.cancelled.canTransitionTo(OrderStatus.closed), isTrue);
      expect(OrderStatus.closed.allowedNextStates, isEmpty);
    });
  });
}
