import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'support_resolution_dialog.dart';

class AdminSupportMessage {
  final String id;
  final String senderName;
  final String senderRole; // 'Customer', 'Restaurant Kitchen', 'Delivery Courier', 'Support Agent', 'System Bot'
  final String message;
  final DateTime timestamp;
  final bool isInternalNote;

  const AdminSupportMessage({
    required this.id,
    required this.senderName,
    required this.senderRole,
    required this.message,
    required this.timestamp,
    this.isInternalNote = false,
  });
}

class AdminSupportTicketModel {
  final String id;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String? linkedOrderId;
  final String? restaurantName;
  final int? orderAmountMinor;
  final String subject;
  final String priority; // 'CRITICAL', 'HIGH', 'MEDIUM', 'LOW'
  final String status; // 'OPEN', 'IN_PROGRESS', 'RESOLVED', 'CLOSED'
  final String assignedAgent;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<AdminSupportMessage> messages;

  const AdminSupportTicketModel({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    this.linkedOrderId,
    this.restaurantName,
    this.orderAmountMinor,
    required this.subject,
    required this.priority,
    required this.status,
    this.assignedAgent = 'Unassigned',
    required this.createdAt,
    required this.updatedAt,
    required this.messages,
  });
}

class SupportTicketWorkspace extends StatefulWidget {
  final AdminSupportTicketModel ticket;
  final Function(AdminSupportTicketModel updated) onUpdated;

  const SupportTicketWorkspace({
    super.key,
    required this.ticket,
    required this.onUpdated,
  });

  @override
  State<SupportTicketWorkspace> createState() => _SupportTicketWorkspaceState();
}

class _SupportTicketWorkspaceState extends State<SupportTicketWorkspace> with SingleTickerProviderStateMixin {
  late AdminSupportTicketModel _ticket;
  late TabController _tabController;
  final _inputCtrl = TextEditingController();
  bool _isInternalMode = false;

  final List<String> _agents = [
    'Unassigned',
    'Sarah Jenkins (Lead)',
    'Amit Kumar (Agent)',
    'Vikram Patel (Escalations)',
    'Priya Nair (Tier 2)',
  ];

  @override
  void initState() {
    super.initState();
    _ticket = widget.ticket;
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void didUpdateWidget(covariant SupportTicketWorkspace oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ticket.id != widget.ticket.id) {
      _ticket = widget.ticket;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _inputCtrl.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _inputCtrl.text.trim();
    if (text.isEmpty) return;

    final newMsg = AdminSupportMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      senderName: _isInternalMode ? 'Admin Staff' : 'Support Specialist (Sarah)',
      senderRole: _isInternalMode ? 'Support Agent' : 'Support Agent',
      message: text,
      timestamp: DateTime.now(),
      isInternalNote: _isInternalMode,
    );

    final updatedList = List<AdminSupportMessage>.from(_ticket.messages)..add(newMsg);
    final updatedTicket = AdminSupportTicketModel(
      id: _ticket.id,
      customerId: _ticket.customerId,
      customerName: _ticket.customerName,
      customerPhone: _ticket.customerPhone,
      linkedOrderId: _ticket.linkedOrderId,
      restaurantName: _ticket.restaurantName,
      orderAmountMinor: _ticket.orderAmountMinor,
      subject: _ticket.subject,
      priority: _ticket.priority,
      status: 'IN_PROGRESS',
      assignedAgent: _ticket.assignedAgent == 'Unassigned' ? 'Sarah Jenkins (Lead)' : _ticket.assignedAgent,
      createdAt: _ticket.createdAt,
      updatedAt: DateTime.now(),
      messages: updatedList,
    );

    setState(() {
      _ticket = updatedTicket;
      _inputCtrl.clear();
    });
    widget.onUpdated(updatedTicket);
  }

  void _handleResolveTicket() {
    SupportResolutionDialog.show(
      context,
      ticketId: _ticket.id,
      linkedOrderId: _ticket.linkedOrderId,
      onConfirm: (disposition, compensation, remarks) {
        final resolutionNote = AdminSupportMessage(
          id: 'msg_res_${DateTime.now().millisecondsSinceEpoch}',
          senderName: 'System Bot',
          senderRole: 'System Bot',
          message: 'Ticket marked RESOLVED by Sarah Jenkins. Disposition: $disposition. Compensation: $compensation. Remarks: $remarks',
          timestamp: DateTime.now(),
          isInternalNote: false,
        );

        final updatedList = List<AdminSupportMessage>.from(_ticket.messages)..add(resolutionNote);
        final updatedTicket = AdminSupportTicketModel(
          id: _ticket.id,
          customerId: _ticket.customerId,
          customerName: _ticket.customerName,
          customerPhone: _ticket.customerPhone,
          linkedOrderId: _ticket.linkedOrderId,
          restaurantName: _ticket.restaurantName,
          orderAmountMinor: _ticket.orderAmountMinor,
          subject: _ticket.subject,
          priority: _ticket.priority,
          status: 'RESOLVED',
          assignedAgent: _ticket.assignedAgent,
          createdAt: _ticket.createdAt,
          updatedAt: DateTime.now(),
          messages: updatedList,
        );

        setState(() => _ticket = updatedTicket);
        widget.onUpdated(updatedTicket);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ticket #${_ticket.id} marked as RESOLVED.')),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final publicMessages = _ticket.messages.where((m) => !m.isInternalNote).toList();
    final internalNotes = _ticket.messages.where((m) => m.isInternalNote).toList();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Text('#${_ticket.id}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, fontFamily: 'monospace')),
                          const SizedBox(width: 8),
                          _buildPriorityBadge(_ticket.priority),
                          const SizedBox(width: 8),
                          _buildStatusBadge(_ticket.status),
                        ],
                      ),
                    ),
                    if (_ticket.status != 'RESOLVED')
                      ElevatedButton.icon(
                        icon: const Icon(Icons.check, size: 14, color: Colors.white),
                        label: const Text('MARK RESOLVED', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10)),
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.vegGreen, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), visualDensity: VisualDensity.compact),
                        onPressed: _handleResolveTicket,
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(_ticket.subject, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text('Customer: ${_ticket.customerName} (${_ticket.customerPhone})', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    const Spacer(),
                    const Text('Assigned To: ', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                    DropdownButton<String>(
                      value: _ticket.assignedAgent,
                      isDense: true,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                      items: _agents.map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          final updated = AdminSupportTicketModel(
                            id: _ticket.id,
                            customerId: _ticket.customerId,
                            customerName: _ticket.customerName,
                            customerPhone: _ticket.customerPhone,
                            linkedOrderId: _ticket.linkedOrderId,
                            restaurantName: _ticket.restaurantName,
                            orderAmountMinor: _ticket.orderAmountMinor,
                            subject: _ticket.subject,
                            priority: _ticket.priority,
                            status: _ticket.status,
                            assignedAgent: val,
                            createdAt: _ticket.createdAt,
                            updatedAt: DateTime.now(),
                            messages: _ticket.messages,
                          );
                          setState(() => _ticket = updated);
                          widget.onUpdated(updated);
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Linked Order Banner (if present)
          if (_ticket.linkedOrderId != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: const Color(0xFFF9FAFB),
              child: Row(
                children: [
                  const Icon(Icons.receipt_long, size: 18, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text('Linked Order: #${_ticket.linkedOrderId}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
                  const SizedBox(width: 10),
                  Text('${_ticket.restaurantName ?? "Restaurant"} • ${CurrencyFormatter.formatMinor(_ticket.orderAmountMinor ?? 71200)}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
          const Divider(height: 1),

          // Tab Bar
          TabBar(
            controller: _tabController,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.primary,
            tabs: [
              Tab(text: 'Conversation Thread (${publicMessages.length})'),
              Tab(text: 'Internal Notes (${internalNotes.length})'),
            ],
          ),

          // Tab Views (Messages)
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Tab 0: Public Omnichannel Chat
                ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: publicMessages.length,
                  itemBuilder: (context, idx) => _buildMessageBubble(publicMessages[idx]),
                ),

                // Tab 1: Private Internal Notes
                ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: internalNotes.length,
                  itemBuilder: (context, idx) => _buildInternalNoteCard(internalNotes[idx]),
                ),
              ],
            ),
          ),

          // Response Bar
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _isInternalMode ? Colors.amber.shade50 : const Color(0xFFF9FAFB),
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Public Reply', style: TextStyle(fontSize: 10)),
                      selected: !_isInternalMode,
                      onSelected: (val) => setState(() => _isInternalMode = false),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('🔒 Private Internal Note', style: TextStyle(fontSize: 10)),
                      selected: _isInternalMode,
                      selectedColor: Colors.amber.shade200,
                      onSelected: (val) => setState(() => _isInternalMode = true),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _inputCtrl,
                        decoration: InputDecoration(
                          hintText: _isInternalMode ? 'Type internal notes (invisible to customer)...' : 'Type response to customer & partners...',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: Icon(Icons.send, color: _isInternalMode ? Colors.amber.shade900 : AppColors.primary),
                      onPressed: _sendMessage,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(AdminSupportMessage msg) {
    Color bubbleColor = Colors.grey.shade100;
    Color roleColor = AppColors.textSecondary;

    if (msg.senderRole == 'Customer') {
      bubbleColor = AppColors.primaryLight.withOpacity(0.4);
      roleColor = AppColors.primary;
    } else if (msg.senderRole == 'Support Agent') {
      bubbleColor = Colors.blue.shade50;
      roleColor = Colors.blue.shade800;
    } else if (msg.senderRole == 'Delivery Courier') {
      bubbleColor = Colors.purple.shade50;
      roleColor = Colors.purple.shade800;
    } else if (msg.senderRole == 'Restaurant Kitchen') {
      bubbleColor = Colors.orange.shade50;
      roleColor = Colors.orange.shade800;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: bubbleColor, borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${msg.senderName} (${msg.senderRole})', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: roleColor)),
              Text('${msg.timestamp.hour}:${msg.timestamp.minute.toString().padLeft(2, '0')}', style: const TextStyle(fontSize: 9, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 4),
          Text(msg.message, style: const TextStyle(fontSize: 12, color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _buildInternalNoteCard(AdminSupportMessage note) {
    return Card(
      color: Colors.amber.shade50,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.amber.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.lock, size: 12, color: Colors.brown),
                    const SizedBox(width: 4),
                    Text('INTERNAL NOTE BY ${note.senderName.toUpperCase()}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.brown)),
                  ],
                ),
                Text('${note.timestamp.hour}:${note.timestamp.minute.toString().padLeft(2, '0')}', style: const TextStyle(fontSize: 9, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 6),
            Text(note.message, style: const TextStyle(fontSize: 11, color: Colors.brown)),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityBadge(String priority) {
    Color color = Colors.grey;
    if (priority == 'CRITICAL') color = AppColors.nonVegRed;
    if (priority == 'HIGH') color = Colors.orange.shade800;
    if (priority == 'MEDIUM') color = Colors.amber.shade800;
    if (priority == 'LOW') color = AppColors.vegGreen;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(4)),
      child: Text(priority, style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: color)),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color = Colors.blue;
    if (status == 'RESOLVED') color = AppColors.vegGreen;
    if (status == 'OPEN') color = Colors.orange;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(4)),
      child: Text(status, style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: color)),
    );
  }
}
