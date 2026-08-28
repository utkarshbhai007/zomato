import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';

class SettingsManagementScreen extends StatefulWidget {
  const SettingsManagementScreen({super.key});

  @override
  State<SettingsManagementScreen> createState() => _SettingsManagementScreenState();
}

class _SettingsManagementScreenState extends State<SettingsManagementScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // 1. Commercial & Pricing
  final _commissionCtrl = TextEditingController(text: '15.0');
  final _minOrderCtrl = TextEditingController(text: '99');
  final _baseDeliveryFeeCtrl = TextEditingController(text: '35');
  final _baseDeliveryKmCtrl = TextEditingController(text: '3');
  final _perKmFeeCtrl = TextEditingController(text: '10');
  final _freeDeliveryThresholdCtrl = TextEditingController(text: '499');
  final _platformFeeCtrl = TextEditingController(text: '5');
  final _packagingFeeCtrl = TextEditingController(text: '15');
  final _foodGstPercentCtrl = TextEditingController(text: '5.0');
  final _servicesGstPercentCtrl = TextEditingController(text: '18.0');

  // 2. Operations & Cancellation
  final _maxDeliveryRadiusCtrl = TextEditingController(text: '12.0');
  final _freeCancellationWindowCtrl = TextEditingController(text: '60');
  final _kitchenPrepGraceCtrl = TextEditingController(text: '120');
  final _dispatcherHeartbeatCtrl = TextEditingController(text: '45');
  String _cancellationPenaltyTier = '100% fee if food dispatched';

  // 3. Payment Methods
  bool _enableRazorpay = true;
  bool _razorpayLiveMode = false;
  final _razorpayKeyCtrl = TextEditingController(text: 'rzp_test_1DP5mmOlF5G5ag');
  bool _enableCod = true;
  final _maxCodLimitCtrl = TextEditingController(text: '2000');
  bool _enableUpi = true;
  bool _enableWallet = true;

  // 4. Support Directory
  final _supportPhoneCtrl = TextEditingController(text: '+91 1800-123-9662');
  final _supportEmailCtrl = TextEditingController(text: 'support@zomato-clone.internal');
  final _merchantEmailCtrl = TextEditingController(text: 'merchants@zomato-clone.internal');
  final _fleetSosPhoneCtrl = TextEditingController(text: '+91 9988770011');
  final _officeAddressCtrl = TextEditingController(text: 'Zomato Tower, 100ft Road, Indiranagar, Bengaluru, KA 560038');

  // 5. Notification Templates
  String _selectedTemplate = 'ORDER_CONFIRMED_SMS';
  final Map<String, String> _templateTexts = {
    'ORDER_CONFIRMED_SMS': 'Hi {customer_name}, your order #{order_id} at {restaurant_name} is confirmed! Estimated delivery: {eta_mins} mins.',
    'KITCHEN_PREPARING_PUSH': '🍳 {restaurant_name} is now preparing your delicious meal for order #{order_id}.',
    'RIDER_ASSIGNED_WHATSAPP': '🛵 Delivery partner {rider_name} has been assigned to order #{order_id}. Track live on the Zomato app!',
    'DELIVERED_FEEDBACK_PUSH': '🎉 Your order #{order_id} has been delivered! How was the food from {restaurant_name}? Tap to rate.',
    'ORDER_CANCELLED_SMS': 'Your order #{order_id} has been cancelled. Refund of {amount} has been initiated to your source payment method.',
  };
  late TextEditingController _templateContentCtrl;

  // 6. Feature Flags & Maintenance
  bool _isMaintenanceMode = false;
  final _maintenanceBannerCtrl = TextEditingController(text: 'Scheduled system upgrade in progress. We will be back online shortly!');
  bool _enableSurgePricing = false;
  double _surgeMultiplier = 1.25;
  bool _enableLiveGpsTracking = true;
  bool _enablePromoBanners = true;
  bool _enableAiRecommendations = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    _templateContentCtrl = TextEditingController(text: _templateTexts[_selectedTemplate]);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _commissionCtrl.dispose();
    _minOrderCtrl.dispose();
    _baseDeliveryFeeCtrl.dispose();
    _baseDeliveryKmCtrl.dispose();
    _perKmFeeCtrl.dispose();
    _freeDeliveryThresholdCtrl.dispose();
    _platformFeeCtrl.dispose();
    _packagingFeeCtrl.dispose();
    _foodGstPercentCtrl.dispose();
    _servicesGstPercentCtrl.dispose();
    _maxDeliveryRadiusCtrl.dispose();
    _freeCancellationWindowCtrl.dispose();
    _kitchenPrepGraceCtrl.dispose();
    _dispatcherHeartbeatCtrl.dispose();
    _razorpayKeyCtrl.dispose();
    _maxCodLimitCtrl.dispose();
    _supportPhoneCtrl.dispose();
    _supportEmailCtrl.dispose();
    _merchantEmailCtrl.dispose();
    _fleetSosPhoneCtrl.dispose();
    _officeAddressCtrl.dispose();
    _templateContentCtrl.dispose();
    _maintenanceBannerCtrl.dispose();
    super.dispose();
  }

  void _saveSettings() {
    _templateTexts[_selectedTemplate] = _templateContentCtrl.text.trim();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white, size: 20),
            SizedBox(width: 10),
            Text('Platform settings & configurations successfully updated!', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: AppColors.vegGreen,
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('PLATFORM SETTINGS & CONFIGURATIONS', style: AppTypography.displayLarge),
                SizedBox(height: 2),
                Text('Global marketplace parameters, pricing matrices, operational policies, and feature flags', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.save, size: 16, color: Colors.white),
              label: const Text('SAVE CONFIGURATION ➔', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: _saveSettings,
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Maintenance Mode Banner Warning (if enabled)
        if (_isMaintenanceMode)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.nonVegRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.nonVegRed),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: AppColors.nonVegRed),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '⚠️ GLOBAL MAINTENANCE MODE ACTIVE: All customer, restaurant, and rider apps are currently blocked from placing or dispatching orders.',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.red.shade900),
                  ),
                ),
              ],
            ),
          ),

        // Tabs Header
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.grey.shade200)),
          child: TabBar(
            controller: _tabController,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.primary,
            tabs: const [
              Tab(icon: Icon(Icons.currency_rupee, size: 16), text: 'Commercial'),
              Tab(icon: Icon(Icons.location_on, size: 16), text: 'Operations'),
              Tab(icon: Icon(Icons.payment, size: 16), text: 'Payments'),
              Tab(icon: Icon(Icons.support_agent, size: 16), text: 'Support'),
              Tab(icon: Icon(Icons.notifications_active, size: 16), text: 'Templates'),
              Tab(icon: Icon(Icons.toggle_on, size: 16), text: 'Feature Flags'),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Tab Content
        SizedBox(
          height: 560,
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildCommercialTab(),
              _buildOperationsTab(),
              _buildPaymentsTab(),
              _buildSupportTab(),
              _buildTemplatesTab(),
              _buildFeatureFlagsTab(),
            ],
          ),
        ),
      ],
    );
  }

  // TAB 1: Commercial & Pricing
  Widget _buildCommercialTab() {
    return SingleChildScrollView(
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.grey.shade200)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('PLATFORM COMMISSION & CART BASELINES', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildInputField('DEFAULT COMMISSION TAKE-RATE (%)', _commissionCtrl, suffix: '%', hint: '15.0'),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildInputField('MINIMUM ORDER VALUE (MOV) BASELINE', _minOrderCtrl, prefix: '₹ ', hint: '99'),
                  ),
                ],
              ),
              const Divider(height: 32),

              const Text('DYNAMIC DELIVERY FEE PRICING MATRIX', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildInputField('BASE DELIVERY FEE', _baseDeliveryFeeCtrl, prefix: '₹ ', hint: '35')),
                  const SizedBox(width: 16),
                  Expanded(child: _buildInputField('BASE DISTANCE SLAB', _baseDeliveryKmCtrl, suffix: 'km', hint: '3')),
                  const SizedBox(width: 16),
                  Expanded(child: _buildInputField('PER-KM EXTRA RATE', _perKmFeeCtrl, prefix: '₹ ', suffix: '/km', hint: '10')),
                  const SizedBox(width: 16),
                  Expanded(child: _buildInputField('FREE DELIVERY THRESHOLD', _freeDeliveryThresholdCtrl, prefix: '₹ ', hint: '499')),
                ],
              ),
              const Divider(height: 32),

              const Text('TAXES & ANCILLARY FEES', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildInputField('PLATFORM FLAT FEE', _platformFeeCtrl, prefix: '₹ ', hint: '5')),
                  const SizedBox(width: 16),
                  Expanded(child: _buildInputField('DEFAULT PACKAGING FEE', _packagingFeeCtrl, prefix: '₹ ', hint: '15')),
                  const SizedBox(width: 16),
                  Expanded(child: _buildInputField('FOOD GST RATE', _foodGstPercentCtrl, suffix: '%', hint: '5.0')),
                  const SizedBox(width: 16),
                  Expanded(child: _buildInputField('SERVICES GST RATE', _servicesGstPercentCtrl, suffix: '%', hint: '18.0')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // TAB 2: Operations & Policies
  Widget _buildOperationsTab() {
    return SingleChildScrollView(
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.grey.shade200)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('GEOFENCING & DISPATCH RADIUS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildInputField('MAX OPERATIONAL DELIVERY RADIUS', _maxDeliveryRadiusCtrl, suffix: 'km', hint: '12.0')),
                  const SizedBox(width: 16),
                  Expanded(child: _buildInputField('DISPATCHER HEARTBEAT TIMEOUT', _dispatcherHeartbeatCtrl, suffix: 'seconds', hint: '45')),
                ],
              ),
              const Divider(height: 32),

              const Text('ORDER CANCELLATION GRACE WINDOWS & PENALTY TIERS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildInputField('FREE CANCELLATION WINDOW', _freeCancellationWindowCtrl, suffix: 'seconds', hint: '60')),
                  const SizedBox(width: 16),
                  Expanded(child: _buildInputField('KITCHEN PREP CANCELLATION GRACE', _kitchenPrepGraceCtrl, suffix: 'seconds', hint: '120')),
                ],
              ),
              const SizedBox(height: 16),
              const Text('LATE CANCELLATION PENALTY POLICY *', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
              const SizedBox(height: 4),
              DropdownButtonFormField<String>(
                value: _cancellationPenaltyTier,
                isExpanded: true,
                decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                items: const [
                  DropdownMenuItem(value: '100% fee if food dispatched', child: Text('100% Cancellation Fee once rider is on the way (No Refund)', style: TextStyle(fontSize: 12))),
                  DropdownMenuItem(value: '50% fee if food prepared', child: Text('50% Cancellation Fee if kitchen began cooking', style: TextStyle(fontSize: 12))),
                  DropdownMenuItem(value: 'Full refund wallet credit only', child: Text('Full Refund provided as non-expiring Wallet Balance', style: TextStyle(fontSize: 12))),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _cancellationPenaltyTier = val);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // TAB 3: Payment Gateways
  Widget _buildPaymentsTab() {
    return SingleChildScrollView(
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.grey.shade200)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('ONLINE PAYMENT GATEWAYS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('Razorpay Online Gateway (Cards, UPI, Netbanking)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                subtitle: const Text('Primary payments processor for digital transactions', style: TextStyle(fontSize: 11)),
                value: _enableRazorpay,
                activeColor: AppColors.primary,
                onChanged: (val) => setState(() => _enableRazorpay = val),
              ),
              if (_enableRazorpay) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildInputField('RAZORPAY KEY ID', _razorpayKeyCtrl, hint: 'rzp_test_...'),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('ENVIRONMENT MODE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              ChoiceChip(
                                label: const Text('TEST / SANDBOX', style: TextStyle(fontSize: 10)),
                                selected: !_razorpayLiveMode,
                                onSelected: (val) => setState(() => _razorpayLiveMode = false),
                              ),
                              const SizedBox(width: 8),
                              ChoiceChip(
                                label: const Text('PRODUCTION LIVE', style: TextStyle(fontSize: 10)),
                                selected: _razorpayLiveMode,
                                selectedColor: Colors.green.shade100,
                                onSelected: (val) => setState(() => _razorpayLiveMode = true),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              const Divider(height: 32),

              const Text('CASH ON DELIVERY (COD) & WALLET CONTROLS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('Enable Cash on Delivery (COD)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                subtitle: const Text('Allow cash collection by delivery courier at customer doorstep', style: TextStyle(fontSize: 11)),
                value: _enableCod,
                activeColor: AppColors.primary,
                onChanged: (val) => setState(() => _enableCod = val),
              ),
              if (_enableCod)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildInputField('MAXIMUM ALLOWED COD ORDER AMOUNT', _maxCodLimitCtrl, prefix: '₹ ', hint: '2000'),
                ),
              SwitchListTile(
                title: const Text('Enable UPI Direct Intent (GPay, PhonePe, Paytm)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                value: _enableUpi,
                activeColor: AppColors.primary,
                onChanged: (val) => setState(() => _enableUpi = val),
              ),
              SwitchListTile(
                title: const Text('Enable Zomato In-App Wallet & Instant Refunds', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                value: _enableWallet,
                activeColor: AppColors.primary,
                onChanged: (val) => setState(() => _enableWallet = val),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // TAB 4: Support Directory
  Widget _buildSupportTab() {
    return SingleChildScrollView(
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.grey.shade200)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('CUSTOMER & MERCHANT CONTACT CHANNELS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildInputField('CUSTOMER TOLL-FREE HELPLINE', _supportPhoneCtrl, hint: '+91 1800...')),
                  const SizedBox(width: 16),
                  Expanded(child: _buildInputField('SUPPORT DESK EMAIL', _supportEmailCtrl, hint: 'support@...')),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildInputField('MERCHANT ESCALATIONS EMAIL', _merchantEmailCtrl, hint: 'merchants@...')),
                  const SizedBox(width: 16),
                  Expanded(child: _buildInputField('FLEET EMERGENCY SOS LINE', _fleetSosPhoneCtrl, hint: '+91 99...')),
                ],
              ),
              const Divider(height: 32),

              const Text('REGISTERED BUSINESS LEGAL ENTITY', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 12),
              _buildInputField('REGISTERED OFFICE ADDRESS', _officeAddressCtrl, hint: 'Full physical address...'),
            ],
          ),
        ),
      ),
    );
  }

  // TAB 5: Notification Templates
  Widget _buildTemplatesTab() {
    return SingleChildScrollView(
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.grey.shade200)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('TRANSACTIONAL NOTIFICATION EVENT TEMPLATES', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('SELECT NOTIFICATION EVENT *', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        DropdownButtonFormField<String>(
                          value: _selectedTemplate,
                          isExpanded: true,
                          decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                          items: _templateTexts.keys
                              .map((k) => DropdownMenuItem(value: k, child: Text(k, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              _templateTexts[_selectedTemplate] = _templateContentCtrl.text.trim();
                              setState(() {
                                _selectedTemplate = val;
                                _templateContentCtrl.text = _templateTexts[val] ?? '';
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              const Text('TEMPLATE BODY (SMS / WHATSAPP / PUSH) *', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
              const SizedBox(height: 4),
              TextField(
                controller: _templateContentCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Enter template content with dynamic placeholders...',
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),

              const Text('SUPPORTED DYNAMIC PLACEHOLDERS:', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _buildVariableChip('{customer_name}'),
                  _buildVariableChip('{order_id}'),
                  _buildVariableChip('{restaurant_name}'),
                  _buildVariableChip('{eta_mins}'),
                  _buildVariableChip('{rider_name}'),
                  _buildVariableChip('{amount}'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // TAB 6: Feature Flags & Maintenance
  Widget _buildFeatureFlagsTab() {
    return SingleChildScrollView(
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.grey.shade200)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('GLOBAL EMERGENCY MAINTENANCE MODE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.nonVegRed)),
              const SizedBox(height: 8),
              SwitchListTile(
                title: const Text('Maintenance Mode (Global Kill-Switch)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                subtitle: const Text('Blocks user ordering and puts app in maintenance state', style: TextStyle(fontSize: 11)),
                value: _isMaintenanceMode,
                activeColor: AppColors.nonVegRed,
                onChanged: (val) => setState(() => _isMaintenanceMode = val),
              ),
              if (_isMaintenanceMode)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildInputField('MAINTENANCE ANNOUNCEMENT BANNER TEXT', _maintenanceBannerCtrl, hint: 'System upgrade message...'),
                ),
              const Divider(height: 32),

              const Text('OPERATIONAL FEATURE FLAGS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('Rain / Heavy Demand Surge Pricing Multiplier', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                subtitle: Text('Apply ${_surgeMultiplier}x surge multiplier on delivery fees during peak/rain periods', style: const TextStyle(fontSize: 11)),
                value: _enableSurgePricing,
                activeColor: Colors.amber.shade800,
                onChanged: (val) => setState(() => _enableSurgePricing = val),
              ),
              if (_enableSurgePricing)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      const Text('Surge Multiplier: ', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      Expanded(
                        child: Slider(
                          value: _surgeMultiplier,
                          min: 1.0,
                          max: 2.5,
                          divisions: 6,
                          label: '${_surgeMultiplier}x',
                          activeColor: Colors.amber.shade800,
                          onChanged: (val) => setState(() => _surgeMultiplier = val),
                        ),
                      ),
                      Text('${_surgeMultiplier}x', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                    ],
                  ),
                ),
              SwitchListTile(
                title: const Text('Live GPS Courier Telematics & WebSockets', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                subtitle: const Text('Broadcast real-time courier coordinates to customer tracking maps', style: TextStyle(fontSize: 11)),
                value: _enableLiveGpsTracking,
                activeColor: AppColors.primary,
                onChanged: (val) => setState(() => _enableLiveGpsTracking = val),
              ),
              SwitchListTile(
                title: const Text('Homepage Carousel Promotional Banners', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                value: _enablePromoBanners,
                activeColor: AppColors.primary,
                onChanged: (val) => setState(() => _enablePromoBanners = val),
              ),
              SwitchListTile(
                title: const Text('AI Smart Restaurant & Item Recommendations', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                value: _enableAiRecommendations,
                activeColor: AppColors.primary,
                onChanged: (val) => setState(() => _enableAiRecommendations = val),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller, {String? prefix, String? suffix, String? hint}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            prefixText: prefix,
            suffixText: suffix,
            hintText: hint,
            isDense: true,
          ),
        ),
      ],
    );
  }

  Widget _buildVariableChip(String variable) {
    return InkWell(
      onTap: () {
        final current = _templateContentCtrl.text;
        _templateContentCtrl.text = '$current $variable';
      },
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppColors.primary.withOpacity(0.3)),
        ),
        child: Text(variable, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary, fontFamily: 'monospace')),
      ),
    );
  }
}
