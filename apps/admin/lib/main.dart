import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';

void main() {
  runApp(const AdminWebDashboard());
}

class AdminWebDashboard extends StatelessWidget {
  const AdminWebDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Admin Web Dashboard',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: const AdminMainLayout(),
    );
  }
}

class AdminMainLayout extends StatefulWidget {
  const AdminMainLayout({super.key});

  @override
  State<AdminMainLayout> createState() => _AdminMainLayoutState();
}

class _AdminMainLayoutState extends State<AdminMainLayout> {
  int _selectedNavIndex = 0;
  final SupportRepository _supportRepo = MockSupportRepository();
  final TextEditingController _agentReplyController = TextEditingController();

  List<SupportTicketModel> _tickets = [];
  SupportTicketModel? _selectedTicket;
  List<SupportMessageModel> _messages = [];

  final List<RestaurantModel> _pendingRestaurants = [
    const RestaurantModel(
      id: 'rest_pending_1',
      ownerId: 'owner_99',
      name: 'Tandoori Nights & Grills',
      description: 'North Indian Kebabs and Tandoori Delicacies',
      cuisines: ['North Indian', 'Kebabs'],
      lat: 12.97,
      lng: 77.59,
      address: 'Koramangala 5th Block, Bengaluru',
      status: RestaurantStatus.pending,
      openingTime: '11:00',
      closingTime: '23:00',
      fssaiLicense: '11223344556677',
    ),
  ];

  final List<CouponModel> _coupons = [
    CouponModel(
      id: 'c1',
      code: 'WELCOME50',
      type: CouponType.flat,
      value: 5000,
      minOrderValueMinor: 20000,
      validFrom: DateTime.now().subtract(const Duration(days: 5)),
      validUntil: DateTime.now().add(const Duration(days: 30)),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadTickets();
  }

  Future<void> _loadTickets() async {
    final res = await _supportRepo.getAllTickets();
    if (res.isSuccess) {
      setState(() {
        _tickets = res.successOrNull!;
        if (_tickets.isNotEmpty) {
          _selectedTicket = _tickets.first;
          _loadMessages(_selectedTicket!.id);
        }
      });
    }
  }

  Future<void> _loadMessages(String ticketId) async {
    final res = await _supportRepo.getTicketMessages(ticketId);
    if (res.isSuccess) {
      setState(() => _messages = res.successOrNull!);
    }
  }

  Future<void> _sendAgentReply() async {
    if (_selectedTicket == null || _agentReplyController.text.trim().isEmpty) return;
    final text = _agentReplyController.text.trim();
    _agentReplyController.clear();

    final res = await _supportRepo.sendMessage(
      ticketId: _selectedTicket!.id,
      senderId: 'agent_1',
      senderName: 'Support Agent Priya',
      senderRole: UserRole.supportAgent,
      message: text,
    );

    if (res.isSuccess) {
      _loadMessages(_selectedTicket!.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar Web Navigation
          NavigationRail(
            selectedIndex: _selectedNavIndex,
            onDestinationSelected: (index) => setState(() => _selectedNavIndex = index),
            labelType: NavigationRailLabelType.all,
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                children: [
                  const Icon(Icons.delivery_dining, size: 36, color: AppColors.primary),
                  const SizedBox(height: 4),
                  Text('ADMIN', style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            destinations: const [
              NavigationRailDestination(icon: Icon(Icons.dashboard), label: Text('Overview')),
              NavigationRailDestination(icon: Icon(Icons.storefront), label: Text('Approvals')),
              NavigationRailDestination(icon: Icon(Icons.confirmation_number), label: Text('Coupons')),
              NavigationRailDestination(icon: Icon(Icons.support_agent), label: Text('Support')),
              NavigationRailDestination(icon: Icon(Icons.settings), label: Text('Settings')),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1),

          // Main Web Content Panel
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: IndexedStack(
                index: _selectedNavIndex,
                children: [
                  // Tab 0: Overview Dashboard
                  SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('PLATFORM PERFORMANCE OVERVIEW', style: AppTypography.displayLarge),
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            SizedBox(width: 260, child: _buildMetricCard('Gross Merchandise Value (GMV)', '₹1,24,500.00', Icons.payments, AppColors.infoBlue)),
                            SizedBox(width: 260, child: _buildMetricCard('Platform Commission (15%)', '₹18,675.00', Icons.account_balance, AppColors.successGreen)),
                            SizedBox(width: 260, child: _buildMetricCard('Total Orders Today', '428 Orders', Icons.shopping_bag, AppColors.warningOrange)),
                            SizedBox(width: 260, child: _buildMetricCard('Active Merchants / Riders', '45 / 32', Icons.two_wheeler, AppColors.primary)),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Tab 1: Restaurant Approvals
                  ListView(
                    children: [
                      const Text('MERCHANT & RIDER APPROVALS', style: AppTypography.displayLarge),
                      const SizedBox(height: 16),
                      if (_pendingRestaurants.isEmpty)
                        const EmptyStateWidget(
                          title: 'No Pending Approvals',
                          description: 'All submitted merchant KYC applications have been reviewed.',
                        )
                      else
                        ..._pendingRestaurants.map((rest) => Card(
                              child: ListTile(
                                leading: const Icon(Icons.store, color: AppColors.primary),
                                title: Text(rest.name, style: AppTypography.titleMedium),
                                subtitle: Text('${rest.address} • FSSAI: ${rest.fssaiLicense}'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.successGreen),
                                      onPressed: () {
                                        setState(() => _pendingRestaurants.remove(rest));
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Approved ${rest.name}')),
                                        );
                                      },
                                      child: const Text('APPROVE'),
                                    ),
                                  ],
                                ),
                              ),
                            )),
                    ],
                  ),

                  // Tab 2: Coupons Management
                  ListView(
                    children: [
                      const Text('MARKETING & COUPONS', style: AppTypography.displayLarge),
                      const SizedBox(height: 16),
                      ..._coupons.map((c) => Card(
                            child: ListTile(
                              leading: const Icon(Icons.local_offer, color: AppColors.primary),
                              title: Text('Code: ${c.code}', style: AppTypography.titleMedium),
                              subtitle: Text('Flat ₹${c.value / 100} off on orders above ₹${c.minOrderValueMinor / 100}'),
                              trailing: StatusChip(
                                label: c.isValid ? 'ACTIVE' : 'EXPIRED',
                                backgroundColor: AppColors.successGreen.withOpacity(0.15),
                                textColor: AppColors.successGreen,
                              ),
                            ),
                          )),
                    ],
                  ),

                  // Tab 3: Support Chat & Ticket Inbox
                  Row(
                    children: [
                      // Ticket Inbox List
                      SizedBox(
                        width: 320,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('SUPPORT TICKETS', style: AppTypography.titleLarge),
                            const SizedBox(height: 12),
                            Expanded(
                              child: ListView(
                                children: _tickets.map((ticket) => Card(
                                  color: _selectedTicket?.id == ticket.id ? AppColors.primaryLight : null,
                                  child: ListTile(
                                    title: Text(ticket.subject, style: AppTypography.titleMedium),
                                    subtitle: Text('Order #${ticket.orderId ?? 'General'}'),
                                    onTap: () {
                                      setState(() => _selectedTicket = ticket);
                                      _loadMessages(ticket.id);
                                    },
                                  ),
                                )).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const VerticalDivider(width: 32),

                      // Live Agent Chat Panel
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _selectedTicket != null ? 'Ticket #${_selectedTicket!.id} - ${_selectedTicket!.subject}' : 'Select a ticket',
                              style: AppTypography.titleLarge,
                            ),
                            const SizedBox(height: 12),
                            Expanded(
                              child: ListView.builder(
                                itemCount: _messages.length,
                                itemBuilder: (context, index) {
                                  final m = _messages[index];
                                  final isAgent = m.senderRole == UserRole.supportAgent;
                                  return Align(
                                    alignment: isAgent ? Alignment.centerRight : Alignment.centerLeft,
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: isAgent ? AppColors.primary : AppColors.surfaceLight,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(m.senderName, style: TextStyle(color: isAgent ? Colors.white70 : AppColors.primary, fontWeight: FontWeight.bold, fontSize: 11)),
                                          Text(m.message, style: TextStyle(color: isAgent ? Colors.white : AppColors.textPrimary)),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _agentReplyController,
                                    decoration: const InputDecoration(hintText: 'Type official agent reply...'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                AppButton(
                                  text: 'REPLY',
                                  width: 90,
                                  onPressed: _sendAgentReply,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Tab 4: System Settings
                  const SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('PLATFORM CONFIGURATION', style: AppTypography.displayLarge),
                        SizedBox(height: 20),
                        Card(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Column(
                              children: [
                                ListTile(
                                  title: Text('Default Restaurant Commission Rate'),
                                  subtitle: Text('Current: 15%'),
                                  trailing: Icon(Icons.edit),
                                ),
                                Divider(),
                                ListTile(
                                  title: Text('Standard Delivery Fee Base Rate'),
                                  subtitle: Text('Current: ₹40.00'),
                                  trailing: Icon(Icons.edit),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(icon, color: color, size: 24),
              ],
            ),
            const SizedBox(height: 12),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: AppTypography.headlineMedium.copyWith(color: color)),
            ),
          ],
        ),
      ),
    );
  }
}
