import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:ui/ui.dart';

class WebLegalPagesModal extends StatefulWidget {
  final int initialTabIndex;

  const WebLegalPagesModal({super.key, this.initialTabIndex = 0});

  static Future<void> show(BuildContext context, {int initialTabIndex = 0}) {
    return showDialog(
      context: context,
      builder: (ctx) => WebLegalPagesModal(initialTabIndex: initialTabIndex),
    );
  }

  @override
  State<WebLegalPagesModal> createState() => _WebLegalPagesModalState();
}

class _WebLegalPagesModalState extends State<WebLegalPagesModal> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String> _tabs = [
    'Terms of Service',
    'Privacy Policy',
    'Refund & Cancellation',
    'Restaurant Partner Terms',
    'Rider Partner Terms',
    'Cookies & Analytics',
    'Promotional Consent',
    'Account Deletion',
    'Payment Disclaimer',
    'Contact & Support',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: _tabs.length,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, _tabs.length - 1),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 850,
        height: 650,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(Icons.gavel, color: AppColors.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Legal, Policies & Compliance Center (v${LegalPolicies.version})',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const Divider(height: 20),

            // Tab Bar with Horizontal Scroll
            TabBar(
              controller: _tabController,
              isScrollable: true,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              tabs: _tabs.map((t) => Tab(text: t)).toList(),
            ),
            const SizedBox(height: 12),

            // Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Tab 0: Terms of Service
                  _buildLegalSection(
                    title: LegalPolicies.termsAndConditionsTitle,
                    content: LegalPolicies.termsAndConditionsContent,
                  ),

                  // Tab 1: Privacy Policy
                  _buildLegalSection(
                    title: LegalPolicies.privacyPolicyTitle,
                    content: LegalPolicies.privacyPolicyContent,
                  ),

                  // Tab 2: Refund & Cancellation
                  _buildLegalSection(
                    title: LegalPolicies.refundPolicyTitle,
                    content: LegalPolicies.refundPolicyContent,
                  ),

                  // Tab 3: Restaurant Partner Terms
                  _buildLegalSection(
                    title: LegalPolicies.restaurantPartnerTermsTitle,
                    content: LegalPolicies.restaurantPartnerTermsContent,
                  ),

                  // Tab 4: Rider Partner Terms
                  _buildLegalSection(
                    title: LegalPolicies.riderPartnerTermsTitle,
                    content: LegalPolicies.riderPartnerTermsContent,
                  ),

                  // Tab 5: Cookies & Analytics
                  _buildLegalSection(
                    title: LegalPolicies.cookiePolicyTitle,
                    content: LegalPolicies.cookiePolicyContent,
                  ),

                  // Tab 6: Promotional Consent
                  _buildLegalSection(
                    title: LegalPolicies.promotionalConsentTitle,
                    content: LegalPolicies.promotionalConsentContent,
                  ),

                  // Tab 7: Account & Data Deletion
                  _buildLegalSection(
                    title: LegalPolicies.accountDeletionTitle,
                    content: LegalPolicies.accountDeletionContent,
                  ),

                  // Tab 8: Payment Disclaimer
                  _buildLegalSection(
                    title: LegalPolicies.paymentDisclaimerTitle,
                    content: LegalPolicies.paymentDisclaimerContent,
                  ),

                  // Tab 9: Contact Us
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Get in Touch with Customer Support & Grievance Officer', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 12),
                          const ListTile(
                            leading: Icon(Icons.phone_in_talk, color: AppColors.primary),
                            title: Text('Toll-Free Customer Care Helpline', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            subtitle: Text('+91 1800-123-9662 (Available 24/7)', style: TextStyle(fontSize: 11)),
                          ),
                          const ListTile(
                            leading: Icon(Icons.email, color: AppColors.primary),
                            title: Text('Support & Dispute Resolutions Email', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            subtitle: Text('support@zomato-clone.internal', style: TextStyle(fontSize: 11)),
                          ),
                          const ListTile(
                            leading: Icon(Icons.security, color: AppColors.primary),
                            title: Text('Data Protection & Grievance Officer (DPDP Act)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            subtitle: Text('grievance.officer@zomato-clone.internal', style: TextStyle(fontSize: 11)),
                          ),
                          const ListTile(
                            leading: Icon(Icons.location_city, color: AppColors.primary),
                            title: Text('Registered Headquarters Office', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            subtitle: Text('Zomato Tower, 100ft Road, Indiranagar, Bengaluru, Karnataka 560038', style: TextStyle(fontSize: 11)),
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
    );
  }

  Widget _buildLegalSection({required String title, required String content}) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 12),
          Text(content.trim(), style: const TextStyle(fontSize: 12, height: 1.6, color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}
