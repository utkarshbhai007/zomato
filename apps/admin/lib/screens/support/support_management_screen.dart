import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'support_ticket_workspace.dart';
import 'support_resolution_dialog.dart';

class SupportManagementScreen extends StatefulWidget {
  const SupportManagementScreen({super.key});

  @override
  State<SupportManagementScreen> createState() => _SupportManagementScreenState();
}

class _SupportManagementScreenState extends State<SupportManagementScreen> {
  String _searchQuery = '';
  String _selectedStatus = 'All Statuses';
  String _selectedPriority = 'All Priorities';
  AdminSupportTicketModel? _selectedTicket;

  final List<AdminSupportTicketModel> _tickets = [
    AdminSupportTicketModel(
      id: 'TCK_8912',
      customerId: 'user_01',
      customerName: 'Utkarsh Anand',
      customerPhone: '+919876543210',
      linkedOrderId: 'ORD_4891',
      restaurantName: 'Spice Junction Biryani',
      orderAmountMinor: 71200,
      subject: 'Missing Drink Item (2x Thums Up) in Delivery',
      priority: 'HIGH',
      status: 'IN_PROGRESS',
      assignedAgent: 'Sarah Jenkins (Lead)',
      createdAt: DateTime.now().subtract(const Duration(minutes: 40)),
      updatedAt: DateTime.now().subtract(const Duration(minutes: 5)),
      messages: [
        AdminSupportMessage(
          id: 'msg_01',
          senderName: 'Utkarsh Anand',
          senderRole: 'Customer',
          message: 'Hi, I received my biryani order #ORD_4891 but both cans of Thums Up were missing from the package.',
          timestamp: DateTime.now().subtract(const Duration(minutes: 38)),
        ),
        AdminSupportMessage(
          id: 'msg_02',
          senderName: 'Rohan Sharma',
          senderRole: 'Delivery Courier',
          message: 'I collected the sealed bag from the restaurant counter directly as handed over.',
          timestamp: DateTime.now().subtract(const Duration(minutes: 25)),
        ),
        AdminSupportMessage(
          id: 'msg_03',
          senderName: 'Spice Junction Chef',
          senderRole: 'Restaurant Kitchen',
          message: 'Apologies, during the peak rush hour our beverage dispenser counter missed packing the cold drinks.',
          timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
        ),
        AdminSupportMessage(
          id: 'msg_04',
          senderName: 'Sarah Jenkins',
          senderRole: 'Support Agent',
          message: 'Verified merchant confirmation. Authorizing an instant refund of ₹80.00 to customer wallet.',
          timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
          isInternalNote: true,
        ),
      ],
    ),
    AdminSupportTicketModel(
      id: 'TCK_8840',
      customerId: 'user_02',
      customerName: 'Priya Sharma',
      customerPhone: '+919876543211',
      linkedOrderId: 'ORD_4820',
      restaurantName: 'Punjab Grill & Curry House',
      orderAmountMinor: 48500,
      subject: 'Food Container Spillage / Gravy Leakage in Transit',
      priority: 'CRITICAL',
      status: 'OPEN',
      assignedAgent: 'Unassigned',
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      updatedAt: DateTime.now().subtract(const Duration(minutes: 20)),
      messages: [
        AdminSupportMessage(
          id: 'msg_11',
          senderName: 'Priya Sharma',
          senderRole: 'Customer',
          message: 'The paneer butter masala container lid was cracked and gravy leaked inside the paper bag.',
          timestamp: DateTime.now().subtract(const Duration(minutes: 50)),
        ),
      ],
    ),
    AdminSupportTicketModel(
      id: 'TCK_8710',
      customerId: 'rider_01',
      customerName: 'Rohan Sharma (Courier)',
      customerPhone: '+919876543210',
      linkedOrderId: 'ORD_4710',
      restaurantName: 'The Burger Hub & Shakes',
      orderAmountMinor: 39000,
      subject: 'Customer Unreachable at Delivery Gate / 15 Min Delay',
      priority: 'MEDIUM',
      status: 'OPEN',
      assignedAgent: 'Amit Kumar (Agent)',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 1)),
      messages: [
        AdminSupportMessage(
          id: 'msg_21',
          senderName: 'Rohan Sharma',
          senderRole: 'Delivery Courier',
          message: 'Customer phone was switched off at gate for 15 minutes. Requesting wait-time incentive reimbursement.',
          timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        ),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    if (_tickets.isNotEmpty) {
      _selectedTicket = _tickets.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _tickets.where((t) {
      final q = _searchQuery.toLowerCase();
      final matchesSearch = t.id.toLowerCase().contains(q) ||
          t.customerName.toLowerCase().contains(q) ||
          t.subject.toLowerCase().contains(q) ||
          (t.linkedOrderId != null && t.linkedOrderId!.toLowerCase().contains(q));

      if (!matchesSearch) return false;

      if (_selectedStatus != 'All Statuses' && t.status != _selectedStatus) return false;
      if (_selectedPriority != 'All Priorities' && t.priority != _selectedPriority) return false;

      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('SUPPORT TICKETING & DISPUTES DESK', style: AppTypography.displayLarge),
                SizedBox(height: 2),
                Text('Omnichannel customer care, restaurant incident mediation, and courier disputes resolution', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Multi-Filter Toolbar
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.grey.shade200)),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search Ticket ID (TCK_...), Customer, or Linked Order (ORD_...)...',
                      prefixIcon: const Icon(Icons.search, size: 18),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                    ),
                    onChanged: (val) => setState(() => _searchQuery = val),
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: _selectedStatus,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  items: ['All Statuses', 'OPEN', 'IN_PROGRESS', 'RESOLVED']
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedStatus = val);
                  },
                ),
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: _selectedPriority,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  items: ['All Priorities', 'CRITICAL', 'HIGH', 'MEDIUM', 'LOW']
                      .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedPriority = val);
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Main Multi-Pane Area
        SizedBox(
          height: 600,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left Pane: Ticket Queue List
              SizedBox(
                width: 380,
                child: filtered.isEmpty
                    ? const EmptyStateWidget(
                        title: 'No Tickets In Queue',
                        description: 'All support inquiries have been addressed.',
                      )
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, idx) {
                          final t = filtered[idx];
                          final isSelected = _selectedTicket?.id == t.id;

                          return Card(
                            elevation: isSelected ? 2 : 0,
                            margin: const EdgeInsets.only(bottom: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(color: isSelected ? AppColors.primary : Colors.grey.shade200, width: isSelected ? 1.5 : 1),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () => setState(() => _selectedTicket = t),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text('#${t.id}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, fontFamily: 'monospace')),
                                        _buildPriorityPill(t.priority),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(t.subject, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            t.linkedOrderId != null ? '${t.customerName} • #${t.linkedOrderId}' : t.customerName,
                                            style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(t.status, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: t.status == 'RESOLVED' ? AppColors.vegGreen : Colors.orange)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(width: 14),

              // Right Pane: Active Workspace
              Expanded(
                child: _selectedTicket == null
                    ? const Center(child: Text('Select a support ticket from the inbox to open conversation.', style: TextStyle(color: AppColors.textSecondary)))
                    : SupportTicketWorkspace(
                        key: ValueKey(_selectedTicket!.id),
                        ticket: _selectedTicket!,
                        onUpdated: (updated) {
                          setState(() {
                            final idx = _tickets.indexWhere((t) => t.id == updated.id);
                            if (idx != -1) _tickets[idx] = updated;
                            _selectedTicket = updated;
                          });
                        },
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPriorityPill(String priority) {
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
}
