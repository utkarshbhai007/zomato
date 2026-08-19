import 'dart:async';
import 'package:core/core.dart';
import 'package:models/models.dart';

abstract class SupportRepository {
  Future<Result<SupportTicketModel, AppException>> createTicket({
    required String createdBy,
    required UserRole role,
    String? orderId,
    required String subject,
    required String description,
  });

  Future<Result<List<SupportTicketModel>, AppException>> getCustomerTickets(String userId);
  Future<Result<List<SupportTicketModel>, AppException>> getAllTickets();
  Future<Result<List<SupportMessageModel>, AppException>> getTicketMessages(String ticketId);
  Future<Result<SupportMessageModel, AppException>> sendMessage({
    required String ticketId,
    required String senderId,
    required String senderName,
    required UserRole senderRole,
    required String message,
  });
}

class MockSupportRepository implements SupportRepository {
  final Map<String, SupportTicketModel> _tickets = {
    't_101': SupportTicketModel(
      id: 't_101',
      createdBy: 'user_demo',
      role: UserRole.customer,
      orderId: 'ORD_1001',
      subject: 'Delay in food delivery',
      description: 'Order is taking longer than expected.',
      status: 'open',
      priority: 'high',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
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

  @override
  Future<Result<SupportTicketModel, AppException>> createTicket({
    required String createdBy,
    required UserRole role,
    String? orderId,
    required String subject,
    required String description,
  }) async {
    final ticketId = 't_${DateTime.now().millisecondsSinceEpoch}';
    final newTicket = SupportTicketModel(
      id: ticketId,
      createdBy: createdBy,
      role: role,
      orderId: orderId,
      subject: subject,
      description: description,
      status: 'open',
      priority: 'medium',
      createdAt: DateTime.now(),
    );

    _tickets[ticketId] = newTicket;
    _messages[ticketId] = [
      SupportMessageModel(
        id: 'm_${DateTime.now().millisecondsSinceEpoch}',
        ticketId: ticketId,
        senderId: createdBy,
        senderName: 'Customer',
        senderRole: role,
        message: description,
        timestamp: DateTime.now(),
      ),
    ];

    return Success(newTicket);
  }

  @override
  Future<Result<List<SupportTicketModel>, AppException>> getCustomerTickets(String userId) async {
    final list = _tickets.values.where((t) => t.createdBy == userId).toList();
    return Success(list);
  }

  @override
  Future<Result<List<SupportTicketModel>, AppException>> getAllTickets() async {
    return Success(_tickets.values.toList());
  }

  @override
  Future<Result<List<SupportMessageModel>, AppException>> getTicketMessages(String ticketId) async {
    return Success(_messages[ticketId] ?? []);
  }

  @override
  Future<Result<SupportMessageModel, AppException>> sendMessage({
    required String ticketId,
    required String senderId,
    required String senderName,
    required UserRole senderRole,
    required String message,
  }) async {
    final newMsg = SupportMessageModel(
      id: 'm_${DateTime.now().millisecondsSinceEpoch}',
      ticketId: ticketId,
      senderId: senderId,
      senderName: senderName,
      senderRole: senderRole,
      message: message,
      timestamp: DateTime.now(),
    );

    _messages.putIfAbsent(ticketId, () => []).add(newMsg);
    return Success(newMsg);
  }
}
