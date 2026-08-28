import 'dart:async';
import 'package:core/core.dart';
import 'package:models/models.dart';
import '../services/security_policy_service.dart';

abstract class SupportRepository {
  Future<Result<SupportTicketModel, AppException>> createTicket({
    required String createdBy,
    String? userName,
    String? userPhone,
    required UserRole role,
    String? orderId,
    String? restaurantId,
    String? restaurantName,
    String? riderId,
    String? riderName,
    String category = 'general_inquiry',
    required String subject,
    required String description,
    String priority = 'medium',
  });

  Future<Result<SupportTicketModel, AppException>> assignTicket({
    required String ticketId,
    required String agentId,
    required String agentName,
    required String actorId,
    required UserRole actorRole,
  });

  Future<Result<SupportTicketModel, AppException>> updateTicketPriority({
    required String ticketId,
    required String priority,
    required String actorId,
    required UserRole actorRole,
  });

  Future<Result<SupportTicketModel, AppException>> updateTicketStatus({
    required String ticketId,
    required String newStatus,
    required String actorId,
    required UserRole actorRole,
  });

  Future<Result<SupportTicketModel, AppException>> resolveTicket({
    required String ticketId,
    required String resolutionNotes,
    String? resolutionAction,
    int? compensationMinor,
    required String actorId,
    required UserRole actorRole,
  });

  Future<Result<SupportTicketModel, AppException>> getTicketById(String ticketId);
  Future<Result<List<SupportTicketModel>, AppException>> getCustomerTickets(String userId);
  Future<Result<List<SupportTicketModel>, AppException>> getRestaurantTickets(String restaurantId);
  Future<Result<List<SupportTicketModel>, AppException>> getRiderTickets(String riderId);
  Future<Result<List<SupportTicketModel>, AppException>> getAllTickets();
  Future<Result<List<SupportMessageModel>, AppException>> getTicketMessages(String ticketId, {bool includeInternalNotes = false});
  Future<Result<SupportMessageModel, AppException>> sendMessage({
    required String ticketId,
    required String senderId,
    required String senderName,
    required UserRole senderRole,
    required String message,
    bool isInternalNote = false,
  });
}

class MockSupportRepository implements SupportRepository {
  final SecurityPolicyService securityPolicyService;

  final Map<String, SupportTicketModel> _tickets = {
    't_101': SupportTicketModel(
      id: 't_101',
      createdBy: 'user_demo',
      userName: 'Rahul Sharma',
      userPhone: '+919876543210',
      role: UserRole.customer,
      orderId: 'ORD_1001',
      category: 'delivery_issue',
      subject: 'Delay in food delivery',
      description: 'Order is taking longer than expected.',
      status: 'open',
      priority: 'high',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
  };

  final Map<String, List<SupportMessageModel>> _messages = {
    't_101': [
      SupportMessageModel(
        id: 'm_1',
        ticketId: 't_101',
        senderId: 'user_demo',
        senderName: 'Rahul Sharma',
        senderRole: UserRole.customer,
        message: 'Hi, my food delivery is delayed. Can you check?',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      SupportMessageModel(
        id: 'm_2',
        ticketId: 't_101',
        senderId: 'agent_1',
        senderName: 'Support Agent Priya',
        senderRole: UserRole.supportAgent,
        message: 'Hello Rahul! I am checking with the delivery partner right away.',
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      ),
    ],
  };

  MockSupportRepository({SecurityPolicyService? securityPolicyService})
      : securityPolicyService = securityPolicyService ?? SecurityPolicyService();

  @override
  Future<Result<SupportTicketModel, AppException>> createTicket({
    required String createdBy,
    String? userName,
    String? userPhone,
    required UserRole role,
    String? orderId,
    String? restaurantId,
    String? restaurantName,
    String? riderId,
    String? riderName,
    String category = 'general_inquiry',
    required String subject,
    required String description,
    String priority = 'medium',
  }) async {
    if (subject.trim().isEmpty || description.trim().isEmpty) {
      return const Failure(ValidationException('Subject and description are required.'));
    }

    final ticketId = 't_${DateTime.now().millisecondsSinceEpoch}';
    final now = DateTime.now();

    final newTicket = SupportTicketModel(
      id: ticketId,
      createdBy: createdBy,
      userName: userName ?? 'User',
      userPhone: userPhone,
      role: role,
      orderId: orderId,
      restaurantId: restaurantId,
      restaurantName: restaurantName,
      riderId: riderId,
      riderName: riderName,
      category: category,
      subject: subject,
      description: description,
      status: 'open',
      priority: priority,
      createdAt: now,
      updatedAt: now,
    );

    _tickets[ticketId] = newTicket;
    _messages[ticketId] = [
      SupportMessageModel(
        id: 'm_${now.millisecondsSinceEpoch}',
        ticketId: ticketId,
        senderId: createdBy,
        senderName: userName ?? 'User',
        senderRole: role,
        message: description,
        timestamp: now,
      ),
    ];

    return Success(newTicket);
  }

  @override
  Future<Result<SupportTicketModel, AppException>> assignTicket({
    required String ticketId,
    required String agentId,
    required String agentName,
    required String actorId,
    required UserRole actorRole,
  }) async {
    final ticket = _tickets[ticketId];
    if (ticket == null) return const Failure(NotFoundException('Ticket not found.'));

    final updated = ticket.copyWith(
      assignedToId: agentId,
      assignedToName: agentName,
      status: ticket.status == 'open' ? 'assigned' : ticket.status,
      updatedAt: DateTime.now(),
    );

    _tickets[ticketId] = updated;

    await sendMessage(
      ticketId: ticketId,
      senderId: actorId,
      senderName: 'System',
      senderRole: UserRole.admin,
      message: 'Ticket assigned to $agentName ($agentId)',
      isInternalNote: true,
    );

    return Success(updated);
  }

  @override
  Future<Result<SupportTicketModel, AppException>> updateTicketPriority({
    required String ticketId,
    required String priority,
    required String actorId,
    required UserRole actorRole,
  }) async {
    final ticket = _tickets[ticketId];
    if (ticket == null) return const Failure(NotFoundException('Ticket not found.'));

    final updated = ticket.copyWith(
      priority: priority,
      updatedAt: DateTime.now(),
    );

    _tickets[ticketId] = updated;
    return Success(updated);
  }

  @override
  Future<Result<SupportTicketModel, AppException>> updateTicketStatus({
    required String ticketId,
    required String newStatus,
    required String actorId,
    required UserRole actorRole,
  }) async {
    final ticket = _tickets[ticketId];
    if (ticket == null) return const Failure(NotFoundException('Ticket not found.'));

    final updated = ticket.copyWith(
      status: newStatus,
      updatedAt: DateTime.now(),
    );

    _tickets[ticketId] = updated;
    return Success(updated);
  }

  @override
  Future<Result<SupportTicketModel, AppException>> resolveTicket({
    required String ticketId,
    required String resolutionNotes,
    String? resolutionAction,
    int? compensationMinor,
    required String actorId,
    required UserRole actorRole,
  }) async {
    final ticket = _tickets[ticketId];
    if (ticket == null) return const Failure(NotFoundException('Ticket not found.'));

    final isFinancialAdjustment = (compensationMinor != null && compensationMinor > 0) ||
        resolutionAction == 'refund_full' ||
        resolutionAction == 'refund_partial' ||
        resolutionAction == 'coupon_compensation';

    // Role Gate: Financial adjustments require elevated role
    if (isFinancialAdjustment && actorRole != UserRole.admin) {
      return const Failure(PermissionException(
        'Elevated admin permission required for financial refund or compensation decisions.',
      ));
    }

    final updated = ticket.copyWith(
      status: 'resolved',
      resolutionNotes: resolutionNotes,
      resolutionAction: resolutionAction ?? 'resolved_no_adjustment',
      compensationMinor: compensationMinor ?? 0,
      updatedAt: DateTime.now(),
    );

    _tickets[ticketId] = updated;

    // Log privileged audit record
    securityPolicyService.logPrivilegedAdminAction(
      actorId: actorId,
      actorRole: actorRole,
      action: isFinancialAdjustment ? 'TICKET_FINANCIAL_ADJUSTMENT' : 'TICKET_RESOLVED',
      resourceType: 'support_ticket',
      resourceId: ticketId,
      afterState: {
        'status': 'resolved',
        'resolutionNotes': resolutionNotes,
        'resolutionAction': resolutionAction,
        'compensationMinor': compensationMinor ?? 0,
        'orderId': ticket.orderId,
        'category': ticket.category,
      },
    );

    return Success(updated);
  }

  @override
  Future<Result<SupportTicketModel, AppException>> getTicketById(String ticketId) async {
    final ticket = _tickets[ticketId];
    if (ticket != null) return Success(ticket);
    return const Failure(NotFoundException('Ticket not found.'));
  }

  @override
  Future<Result<List<SupportTicketModel>, AppException>> getCustomerTickets(String userId) async {
    final list = _tickets.values.where((t) => t.createdBy == userId).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Success(list);
  }

  @override
  Future<Result<List<SupportTicketModel>, AppException>> getRestaurantTickets(String restaurantId) async {
    final list = _tickets.values.where((t) => t.restaurantId == restaurantId || (t.createdBy == restaurantId && t.role == UserRole.restaurantOwner)).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Success(list);
  }

  @override
  Future<Result<List<SupportTicketModel>, AppException>> getRiderTickets(String riderId) async {
    final list = _tickets.values.where((t) => t.riderId == riderId || (t.createdBy == riderId && t.role == UserRole.rider)).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Success(list);
  }

  @override
  Future<Result<List<SupportTicketModel>, AppException>> getAllTickets() async {
    final list = _tickets.values.toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Success(list);
  }

  @override
  Future<Result<List<SupportMessageModel>, AppException>> getTicketMessages(String ticketId, {bool includeInternalNotes = false}) async {
    final all = _messages[ticketId] ?? [];
    if (includeInternalNotes) return Success(all);
    return Success(all.where((m) => !m.isInternalNote).toList());
  }

  @override
  Future<Result<SupportMessageModel, AppException>> sendMessage({
    required String ticketId,
    required String senderId,
    required String senderName,
    required UserRole senderRole,
    required String message,
    bool isInternalNote = false,
  }) async {
    final newMsg = SupportMessageModel(
      id: 'm_${DateTime.now().millisecondsSinceEpoch}',
      ticketId: ticketId,
      senderId: senderId,
      senderName: senderName,
      senderRole: senderRole,
      message: message,
      isInternalNote: isInternalNote,
      timestamp: DateTime.now(),
    );

    _messages.putIfAbsent(ticketId, () => []).add(newMsg);
    return Success(newMsg);
  }
}
