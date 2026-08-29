import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:firebase/firebase.dart';

void main() {
  group('PRD Section 25: Support & Dispute Management Engine Tests', () {
    late SupportRepository supportRepo;
    late SecurityPolicyService securityPolicyService;

    setUp(() {
      securityPolicyService = SecurityPolicyService();
      supportRepo = MockSupportRepository(
        securityPolicyService: securityPolicyService,
      );
    });

    test('1. Customer Order Dispute: Opens order-linked ticket with order reference', () async {
      final res = await supportRepo.createTicket(
        createdBy: 'cust_101',
        userName: 'Aarav Patel',
        userPhone: '+919876543210',
        role: UserRole.customer,
        orderId: 'ORD_9001',
        category: 'food_quality',
        subject: 'Items missing from order',
        description: 'The paneer butter masala was missing from the delivered package.',
        priority: 'high',
      );

      expect(res.isSuccess, isTrue);
      final ticket = res.successOrNull!;
      expect(ticket.orderId, equals('ORD_9001'));
      expect(ticket.category, equals('food_quality'));
      expect(ticket.status, equals('open'));
      expect(ticket.priority, equals('high'));
      expect(ticket.createdBy, equals('cust_101'));

      final messages = await supportRepo.getTicketMessages(ticket.id);
      expect(messages.successOrNull!.length, equals(1));
      expect(messages.successOrNull!.first.message, contains('missing'));
    });

    test('2. Customer General Inquiry: Opens general non-order ticket', () async {
      final res = await supportRepo.createTicket(
        createdBy: 'cust_102',
        userName: 'Pooja Singh',
        role: UserRole.customer,
        category: 'general_inquiry',
        subject: 'Gold Membership query',
        description: 'How do I renew my PriBite Gold membership with UPI autopay?',
        priority: 'medium',
      );

      expect(res.isSuccess, isTrue);
      final ticket = res.successOrNull!;
      expect(ticket.orderId, isNull);
      expect(ticket.category, equals('general_inquiry'));
      expect(ticket.status, equals('open'));
    });

    test('3. Restaurant Settlement Dispute: Opens operational/settlement dispute ticket', () async {
      final res = await supportRepo.createTicket(
        createdBy: 'owner_rest_1',
        userName: 'Sanjay Chef',
        role: UserRole.restaurantOwner,
        restaurantId: 'rest_1',
        restaurantName: 'Spice Junction Biryani & Curry',
        category: 'payout_settlement',
        subject: 'Weekly settlement TDS deduction discrepancy',
        description: 'Weekly payout UTR 882910 has an extra 2% deduction.',
        priority: 'high',
      );

      expect(res.isSuccess, isTrue);
      final ticket = res.successOrNull!;
      expect(ticket.restaurantId, equals('rest_1'));
      expect(ticket.category, equals('payout_settlement'));
      expect(ticket.role, equals(UserRole.restaurantOwner));

      final restTickets = await supportRepo.getRestaurantTickets('rest_1');
      expect(restTickets.successOrNull!.any((t) => t.id == ticket.id), isTrue);
    });

    test('4. Rider Operational Ticket: Opens delivery issue or emergency ticket', () async {
      final res = await supportRepo.createTicket(
        createdBy: 'rider_007',
        userName: 'Vikram Delivery Partner',
        role: UserRole.rider,
        riderId: 'rider_007',
        riderName: 'Vikram Kumar',
        category: 'delivery_issue',
        subject: 'Customer address unreachable / gate locked',
        description: 'Society gate 4 is closed and customer phone is unreachable.',
        priority: 'urgent',
      );

      expect(res.isSuccess, isTrue);
      final ticket = res.successOrNull!;
      expect(ticket.riderId, equals('rider_007'));
      expect(ticket.priority, equals('urgent'));
      expect(ticket.role, equals(UserRole.rider));

      final riderTickets = await supportRepo.getRiderTickets('rider_007');
      expect(riderTickets.successOrNull!.any((t) => t.id == ticket.id), isTrue);
    });

    test('5. Support Agent Assignment & Prioritization: Assigns agent and updates priority', () async {
      final ticketRes = await supportRepo.createTicket(
        createdBy: 'cust_103',
        role: UserRole.customer,
        subject: 'Wrong address entered',
        description: 'Need to update delivery address.',
      );
      final ticketId = ticketRes.successOrNull!.id;

      // Assign agent
      final assignRes = await supportRepo.assignTicket(
        ticketId: ticketId,
        agentId: 'agent_priya',
        agentName: 'Priya Support Lead',
        actorId: 'admin_1',
        actorRole: UserRole.admin,
      );

      expect(assignRes.isSuccess, isTrue);
      expect(assignRes.successOrNull!.assignedToId, equals('agent_priya'));
      expect(assignRes.successOrNull!.status, equals('assigned'));

      // Update priority to urgent
      final prioRes = await supportRepo.updateTicketPriority(
        ticketId: ticketId,
        priority: 'urgent',
        actorId: 'agent_priya',
        actorRole: UserRole.supportAgent,
      );

      expect(prioRes.isSuccess, isTrue);
      expect(prioRes.successOrNull!.priority, equals('urgent'));
    });

    test('6. Internal Notes Separation: Internal notes hidden from client view', () async {
      final ticketRes = await supportRepo.createTicket(
        createdBy: 'cust_104',
        role: UserRole.customer,
        subject: 'Cold food complaint',
        description: 'Food was delivered cold.',
      );
      final ticketId = ticketRes.successOrNull!.id;

      // Public reply to customer
      await supportRepo.sendMessage(
        ticketId: ticketId,
        senderId: 'agent_priya',
        senderName: 'Priya',
        senderRole: UserRole.supportAgent,
        message: 'We are reaching out to the restaurant to investigate.',
        isInternalNote: false,
      );

      // Agent internal note
      await supportRepo.sendMessage(
        ticketId: ticketId,
        senderId: 'agent_priya',
        senderName: 'Priya',
        senderRole: UserRole.supportAgent,
        message: 'INTERNAL NOTE: Rider delivery took 42 mins due to rain. Eligible for compensation.',
        isInternalNote: true,
      );

      // Client view: Internal notes excluded
      final clientMessages = await supportRepo.getTicketMessages(ticketId, includeInternalNotes: false);
      expect(clientMessages.successOrNull!.any((m) => m.isInternalNote), isFalse);

      // Agent / Admin workspace: Internal notes included
      final adminMessages = await supportRepo.getTicketMessages(ticketId, includeInternalNotes: true);
      expect(adminMessages.successOrNull!.any((m) => m.isInternalNote), isTrue);
    });

    test('7. Role Gate on Financial Decisions: Rejects unauthorized refund decisions', () async {
      final ticketRes = await supportRepo.createTicket(
        createdBy: 'cust_105',
        role: UserRole.customer,
        orderId: 'ORD_9001',
        subject: 'Spilled beverage',
        description: 'Beverage was completely spilled.',
      );
      final ticketId = ticketRes.successOrNull!.id;

      // Regular customer or unpermitted agent attempts to grant refund -> Must fail
      final unauthRes = await supportRepo.resolveTicket(
        ticketId: ticketId,
        resolutionNotes: 'Granting full refund',
        resolutionAction: 'refund_full',
        compensationMinor: 35000,
        actorId: 'cust_105',
        actorRole: UserRole.customer,
      );

      expect(unauthRes.isFailure, isTrue);
      expect(unauthRes.failureOrNull, isA<PermissionException>());
    });

    test('8. Financial Adjustment & Audit Trail: Admin resolves with refund & logs audit record', () async {
      final ticketRes = await supportRepo.createTicket(
        createdBy: 'cust_106',
        role: UserRole.customer,
        orderId: 'ORD_9001',
        subject: 'Burnt food complaint',
        description: 'Pizza crust was burnt.',
      );
      final ticketId = ticketRes.successOrNull!.id;

      // Elevated Admin approves refund compensation
      final resolveRes = await supportRepo.resolveTicket(
        ticketId: ticketId,
        resolutionNotes: 'Approved ₹200 wallet compensation after photo verification.',
        resolutionAction: 'refund_partial',
        compensationMinor: 20000,
        actorId: 'admin_finance_01',
        actorRole: UserRole.admin,
      );

      expect(resolveRes.isSuccess, isTrue);
      final resolvedTicket = resolveRes.successOrNull!;
      expect(resolvedTicket.status, equals('resolved'));
      expect(resolvedTicket.compensationMinor, equals(20000));
      expect(resolvedTicket.resolutionAction, equals('refund_partial'));

      // Verify immutable audit log
      final logs = securityPolicyService.auditLogs.where(
        (l) => l.action == 'TICKET_FINANCIAL_ADJUSTMENT' && l.resourceId == ticketId,
      ).toList();
      expect(logs.isNotEmpty, isTrue);
      expect(logs.first.actorId, equals('admin_finance_01'));
      expect(logs.first.afterState!['compensationMinor'], equals(20000));
    });

    test('9. Operational Traceability: Full history retained across lifecycle', () async {
      final initialRes = await supportRepo.getCustomerTickets('user_demo');
      expect(initialRes.isSuccess, isTrue);
      expect(initialRes.successOrNull!.isNotEmpty, isTrue);

      final t101 = await supportRepo.getTicketById('t_101');
      expect(t101.isSuccess, isTrue);
      expect(t101.successOrNull!.id, equals('t_101'));
      expect(t101.successOrNull!.subject, contains('Delay'));
    });
  });
}
