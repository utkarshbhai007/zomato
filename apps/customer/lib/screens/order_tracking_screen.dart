import 'dart:async';
import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';

class OrderTrackingScreen extends StatefulWidget {
  final OrderModel order;
  final Function(OrderStatus)? onSimulateNextState;
  final VoidCallback? onBackToHome;

  const OrderTrackingScreen({
    super.key,
    required this.order,
    this.onSimulateNextState,
    this.onBackToHome,
  });

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  final OrderRepository _orderRepo = FirestoreOrderRepository();
  StreamSubscription<List<OrderModel>>? _orderSub;
  late OrderModel _currentOrder;
  bool _hasReviewed = false;
  final List<String> _chatMessages = [
    'Rider: Hello! I have picked up your order and I am on the way.',
  ];

  @override
  void initState() {
    super.initState();
    _currentOrder = widget.order;
    _orderSub = _orderRepo.streamAllOrders().listen((allOrders) {
      if (mounted) {
        final match = allOrders.firstWhere(
          (o) => o.id == _currentOrder.id,
          orElse: () => _currentOrder,
        );
        if (match.status != _currentOrder.status) {
          setState(() => _currentOrder = match);
        }
      }
    });
  }

  @override
  void dispose() {
    _orderSub?.cancel();
    super.dispose();
  }

  bool get _canCancelOrder =>
      _currentOrder.status == OrderStatus.placed || _currentOrder.status == OrderStatus.accepted;

  String get _estimatedEtaText {
    switch (_currentOrder.status) {
      case OrderStatus.placed:
        return '30-35 mins';
      case OrderStatus.accepted:
        return '25-30 mins';
      case OrderStatus.preparing:
        return '20-25 mins';
      case OrderStatus.readyForPickup:
        return '15-20 mins';
      case OrderStatus.riderAssigned:
        return '15-18 mins';
      case OrderStatus.pickedUp:
        return '10-15 mins';
      case OrderStatus.onTheWay:
        return '5-10 mins (Arriving Soon)';
      case OrderStatus.delivered:
        return 'Delivered 🎉';
      case OrderStatus.cancelled:
        return 'Order Cancelled';
      default:
        return '25-30 mins';
    }
  }

  void _showInvoiceDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Tax Invoice & Receipt', style: AppTypography.titleMedium),
            IconButton(
              icon: const Icon(Icons.close, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Order ID: #${_currentOrder.id}',
                  style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.bold)),
              Text('Date: ${_currentOrder.createdAt.toLocal().toString().split('.')[0]}',
                  style: AppTypography.bodySmall),
              const Divider(height: 20),
              Text('RESTAURANT: ${_currentOrder.restaurantName}',
                  style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary)),
              const Text('FSSAI Lic: 11223344556677 • GSTIN: 29AAAAA0000A1Z5', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              Text('DELIVERY TO:', style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.bold)),
              Text(_currentOrder.customerName, style: AppTypography.bodyMedium),
              Text(_currentOrder.deliveryAddress.formattedAddress, style: AppTypography.bodySmall),
              const Divider(height: 20),
              Text('ITEMS ORDERED:', style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              ..._currentOrder.items.map((i) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${i.quantity}x ${i.item.name}', style: AppTypography.bodySmall),
                        Text(CurrencyFormatter.formatMinor(i.itemTotalMinor),
                            style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  )),
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Item Subtotal', style: AppTypography.bodySmall),
                  Text(CurrencyFormatter.formatMinor(_currentOrder.subtotalMinor), style: AppTypography.bodySmall),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Delivery Partner Fee', style: AppTypography.bodySmall),
                  Text(CurrencyFormatter.formatMinor(_currentOrder.deliveryFeeMinor), style: AppTypography.bodySmall),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Taxes & GST (5%)', style: AppTypography.bodySmall),
                  Text(CurrencyFormatter.formatMinor(_currentOrder.taxMinor), style: AppTypography.bodySmall),
                ],
              ),
              if (_currentOrder.discountMinor > 0) ...[
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Coupon Discount', style: TextStyle(color: AppColors.vegGreen, fontSize: 13)),
                    Text('-${CurrencyFormatter.formatMinor(_currentOrder.discountMinor)}',
                        style: const TextStyle(color: AppColors.vegGreen, fontSize: 13, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('GRAND TOTAL', style: AppTypography.titleMedium),
                  Text(CurrencyFormatter.formatMinor(_currentOrder.grandTotalMinor),
                      style: AppTypography.titleMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Payment Method: ${_currentOrder.paymentMethod.name.toUpperCase()} (VERIFIED)',
                style: const TextStyle(fontSize: 11, color: AppColors.vegGreen, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        actions: [
          AppButton(
            text: 'DOWNLOAD INVOICE RECEIPT',
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Tax invoice receipt saved to device.')),
              );
            },
          ),
        ],
      ),
    );
  }

  void _cancelOrder() async {
    String selectedReason = 'Placed by mistake';
    final List<String> reasons = [
      'Placed by mistake',
      'Delivery time is too long',
      'Forgot to apply discount coupon',
      'Need to change delivery address',
      'Other reason',
    ];

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          title: const Text('Cancel Order?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Please tell us why you want to cancel this order:', style: TextStyle(fontSize: 12)),
              const SizedBox(height: 12),
              ...reasons.map((r) => RadioListTile<String>(
                    value: r,
                    groupValue: selectedReason,
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(r, style: const TextStyle(fontSize: 12)),
                    activeColor: AppColors.primary,
                    onChanged: (val) => setModalState(() => selectedReason = val!),
                  )),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(6)),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle, color: AppColors.vegGreen, size: 16),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text('100% instant refund will be credited to your original payment method / wallet.',
                          style: TextStyle(fontSize: 10, color: Colors.green)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('KEEP ORDER')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.nonVegRed),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('CANCEL ORDER', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );

    if (confirm == true) {
      await _orderRepo.updateOrderStatus(
        orderId: _currentOrder.id,
        newStatus: OrderStatus.cancelled,
        cancellationReason: selectedReason,
      );
      setState(() {
        _currentOrder = OrderModel(
          id: _currentOrder.id,
          customerId: _currentOrder.customerId,
          customerName: _currentOrder.customerName,
          customerPhone: _currentOrder.customerPhone,
          restaurantId: _currentOrder.restaurantId,
          restaurantName: _currentOrder.restaurantName,
          riderId: _currentOrder.riderId,
          riderName: _currentOrder.riderName,
          riderPhone: _currentOrder.riderPhone,
          items: _currentOrder.items,
          subtotalMinor: _currentOrder.subtotalMinor,
          discountMinor: _currentOrder.discountMinor,
          deliveryFeeMinor: _currentOrder.deliveryFeeMinor,
          taxMinor: _currentOrder.taxMinor,
          grandTotalMinor: _currentOrder.grandTotalMinor,
          commissionMinor: _currentOrder.commissionMinor,
          riderEarningMinor: _currentOrder.riderEarningMinor,
          status: OrderStatus.cancelled,
          paymentStatus: _currentOrder.paymentStatus,
          paymentMethod: _currentOrder.paymentMethod,
          deliveryAddress: _currentOrder.deliveryAddress,
          deliveryInstructions: _currentOrder.deliveryInstructions,
          createdAt: _currentOrder.createdAt,
          cancellationReason: selectedReason,
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order cancelled. 100% instant refund initiated.')),
      );
    }
  }

  void _showCallRiderDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.phone, color: AppColors.primary),
            SizedBox(width: 8),
            Text('Call Delivery Partner'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Calling ${_currentOrder.riderName ?? "Rajesh Kumar (Delivery Partner)"}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 6),
            const Text('🔒 Number Masking Active: Your real phone number is protected and hidden for safety.',
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Masked Bridge: +91 80 4710 8899', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  Icon(Icons.call_made, size: 16, color: AppColors.primary),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.vegGreen),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Connecting phone call via secure bridge...')),
              );
            },
            child: const Text('CONNECT CALL', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showChatWithRiderModal() {
    final messageController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          height: MediaQuery.of(context).size.height * 0.7,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: AppColors.primaryLight,
                      child: Icon(Icons.delivery_dining, color: AppColors.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_currentOrder.riderName ?? 'Rajesh Kumar (Rider)',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          const Text('Live Chat • Fast Response',
                              style: TextStyle(fontSize: 10, color: AppColors.vegGreen, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
              ),

              // Chat Messages
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _chatMessages.length,
                  itemBuilder: (ctx, idx) {
                    final msg = _chatMessages[idx];
                    final isRider = msg.startsWith('Rider:');
                    return Align(
                      alignment: isRider ? Alignment.centerLeft : Alignment.centerRight,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: isRider ? const Color(0xFFF1F3F5) : AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          msg,
                          style: TextStyle(
                            fontSize: 12,
                            color: isRider ? AppColors.textPrimary : Colors.white,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Quick Responses
              Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    'Please ring the doorbell',
                    'Leave at the door',
                    'I am waiting outside',
                  ].map((quick) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ActionChip(
                          label: Text(quick, style: const TextStyle(fontSize: 10)),
                          onPressed: () {
                            setModalState(() => _chatMessages.add('You: $quick'));
                            setState(() {});
                          },
                        ),
                      )).toList(),
                ),
              ),

              // Input Bar
              Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom + 8,
                  left: 12,
                  right: 12,
                  top: 8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: messageController,
                        decoration: InputDecoration(
                          hintText: 'Type a message to your rider...',
                          hintStyle: const TextStyle(fontSize: 12),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.send, color: AppColors.primary),
                      onPressed: () {
                        if (messageController.text.trim().isNotEmpty) {
                          setModalState(() {
                            _chatMessages.add('You: ${messageController.text.trim()}');
                          });
                          setState(() {});
                          messageController.clear();
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showReportIssueModal() {
    final List<String> issues = [
      'Items missing from package',
      'Food spilled / packaging damaged',
      'Food quality / taste issue',
      'Order significantly delayed',
      'Wrong items received',
      'Other complaint',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Report an Issue', style: AppTypography.titleMedium),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            const Text('Select the issue you experienced with this order:', style: TextStyle(fontSize: 12)),
            const SizedBox(height: 12),
            ...issues.map((issue) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.report_problem_outlined, color: AppColors.primary, size: 20),
                  title: Text(issue, style: const TextStyle(fontSize: 13)),
                  trailing: const Icon(Icons.chevron_right, size: 18),
                  onTap: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Support ticket raised for "$issue". An agent is reviewing your request.'),
                        duration: const Duration(seconds: 4),
                      ),
                    );
                  },
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineStepper() {
    final steps = [
      {'status': OrderStatus.placed, 'title': 'Order Placed', 'desc': 'Received by system'},
      {'status': OrderStatus.accepted, 'title': 'Accepted', 'desc': 'Restaurant confirmed'},
      {'status': OrderStatus.preparing, 'title': 'Kitchen Preparing', 'desc': 'Cooking fresh food'},
      {'status': OrderStatus.readyForPickup, 'title': 'Food Ready', 'desc': 'Packed & awaiting pickup'},
      {'status': OrderStatus.riderAssigned, 'title': 'Rider Assigned', 'desc': 'Partner heading to restaurant'},
      {'status': OrderStatus.pickedUp, 'title': 'Order Picked Up', 'desc': 'Rider left restaurant'},
      {'status': OrderStatus.onTheWay, 'title': 'On The Way', 'desc': 'Rider near your location'},
      {'status': OrderStatus.delivered, 'title': 'Delivered', 'desc': 'Enjoy your meal!'},
    ];

    final currentIndex = steps.indexWhere((s) => s['status'] == _currentOrder.status);

    if (_currentOrder.status == OrderStatus.cancelled) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(10)),
        child: Row(
          children: [
            const Icon(Icons.cancel, color: AppColors.nonVegRed, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Order Cancelled', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.nonVegRed)),
                  Text(_currentOrder.cancellationReason ?? 'Cancelled by customer',
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: List.generate(steps.length, (idx) {
        final step = steps[idx];
        final isDone = idx <= (currentIndex >= 0 ? currentIndex : 0);
        final isCurrent = idx == currentIndex;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: isDone ? AppColors.vegGreen : Colors.grey.shade300,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isDone ? Icons.check : Icons.circle,
                    size: isDone ? 14 : 8,
                    color: Colors.white,
                  ),
                ),
                if (idx < steps.length - 1)
                  Container(
                    width: 2,
                    height: 24,
                    color: isDone && idx < currentIndex ? AppColors.vegGreen : Colors.grey.shade300,
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step['title'] as String,
                      style: TextStyle(
                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                        fontSize: 13,
                        color: isCurrent ? AppColors.primary : AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      step['desc'] as String,
                      style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showMap = _currentOrder.status == OrderStatus.riderAssigned ||
        _currentOrder.status == OrderStatus.pickedUp ||
        _currentOrder.status == OrderStatus.onTheWay ||
        _currentOrder.status == OrderStatus.delivered;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Live Order Tracking', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long, color: AppColors.primary),
            tooltip: 'Invoice',
            onPressed: _showInvoiceDialog,
          ),
          IconButton(
            icon: const Icon(Icons.help_outline, color: AppColors.textPrimary),
            tooltip: 'Help & Report Issue',
            onPressed: _showReportIssueModal,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. Order Header Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('ORDER #${_currentOrder.id.toUpperCase()}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textSecondary)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _currentOrder.status == OrderStatus.cancelled
                            ? AppColors.nonVegRed.withOpacity(0.1)
                            : AppColors.vegGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _currentOrder.status.name.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: _currentOrder.status == OrderStatus.cancelled ? AppColors.nonVegRed : AppColors.vegGreen,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(_currentOrder.restaurantName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.timer_outlined, size: 16, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Text('ETA: $_estimatedEtaText',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 2. Live Map Card (when active)
          if (showMap) ...[
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: VisualOrderMapWidget(
                  status: _currentOrder.status,
                  restaurantName: _currentOrder.restaurantName,
                  customerAddress: _currentOrder.deliveryAddress.formattedAddress,
                  riderName: _currentOrder.riderName ?? 'Rajesh Kumar',
                  height: 200,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // 3. Delivery Partner Profile Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('DELIVERY PARTNER', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.primaryLight,
                      child: Icon(Icons.person, color: AppColors.primary, size: 26),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_currentOrder.riderName ?? 'Rajesh Kumar',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 2),
                          const Text('⭐ 4.9 (1,240 Deliveries) • Hero Electric KA-05-EJ-1234',
                              style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.vegGreen),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                        icon: const Icon(Icons.phone, size: 16, color: AppColors.vegGreen),
                        label: const Text('Call Partner', style: TextStyle(color: AppColors.vegGreen, fontSize: 12, fontWeight: FontWeight.bold)),
                        onPressed: _showCallRiderDialog,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                        icon: const Icon(Icons.chat_bubble_outline, size: 16, color: Colors.white),
                        label: const Text('Chat with Rider', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        onPressed: _showChatWithRiderModal,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 4. Order Lifecycle Timeline Stepper
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ORDER TIMELINE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 16),
                _buildTimelineStepper(),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 5. Items Summary Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ORDER SUMMARY', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 10),
                ..._currentOrder.items.map((i) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Icon(Icons.circle, size: 10, color: i.item.isVeg ? AppColors.vegGreen : AppColors.nonVegRed),
                          const SizedBox(width: 8),
                          Expanded(child: Text('${i.quantity}x ${i.item.name}', style: const TextStyle(fontSize: 13))),
                          Text(CurrencyFormatter.formatMinor(i.itemTotalMinor), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        ],
                      ),
                    )),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Amount Paid', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    Text(CurrencyFormatter.formatMinor(_currentOrder.grandTotalMinor),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 6. Cancellation & Actions
          if (_canCancelOrder) ...[
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 44),
                side: const BorderSide(color: AppColors.nonVegRed),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              icon: const Icon(Icons.cancel_outlined, color: AppColors.nonVegRed, size: 18),
              label: const Text('CANCEL ORDER (100% INSTANT REFUND)',
                  style: TextStyle(color: AppColors.nonVegRed, fontWeight: FontWeight.bold, fontSize: 12)),
              onPressed: _cancelOrder,
            ),
            const SizedBox(height: 12),
          ],

          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 44),
              side: BorderSide(color: Colors.grey.shade300),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            icon: const Icon(Icons.report_problem_outlined, color: AppColors.textSecondary, size: 18),
            label: const Text('REPORT AN ISSUE / NEED HELP',
                style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 12)),
            onPressed: _showReportIssueModal,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
