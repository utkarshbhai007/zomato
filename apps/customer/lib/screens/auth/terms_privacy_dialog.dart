import 'package:flutter/material.dart';
import 'package:ui/ui.dart';

class TermsPrivacyDialog extends StatelessWidget {
  final VoidCallback onAccept;

  const TermsPrivacyDialog({
    super.key,
    required this.onAccept,
  });

  static void show(BuildContext context, {required VoidCallback onAccept}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => TermsPrivacyDialog(onAccept: onAccept),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            // Handle bar
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),

            // Tab Bar
            const TabBar(
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              tabs: [
                Tab(text: 'Terms of Service'),
                Tab(text: 'Privacy Policy'),
              ],
            ),
            const Divider(height: 1),

            // Tab Views
            Expanded(
              child: TabBarView(
                children: [
                  _buildTermsContent(),
                  _buildPrivacyContent(),
                ],
              ),
            ),

            // Bottom CTA
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: AppButton(
                text: 'I UNDERSTAND & AGREE',
                onPressed: () {
                  Navigator.pop(context);
                  onAccept();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTermsContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Terms of Service (PriBite Platform)', style: AppTypography.titleLarge),
          const SizedBox(height: 8),
          const Text('Effective Date: August 2026', style: TextStyle(color: Colors.grey, fontSize: 12)),
          const Divider(height: 24),
          _buildSection('1. Marketplace Services', 'PriBite operates as a multi-vendor online technology platform connecting independent restaurant partners, riders, and customers. PriBite does not prepare food or control kitchen operations.'),
          _buildSection('2. Account & Eligibility', 'You must be at least 18 years of age or possess legal parental consent. You agree to maintain the confidentiality of your credentials and Phone OTP.'),
          _buildSection('3. Pricing, GST & Taxes', 'All menu prices are determined by partner restaurants. Delivery fees and 5% GST are calculated authoritatively and itemized clearly at checkout.'),
          _buildSection('4. Cancellations & Instant Refunds', 'Orders can be cancelled before kitchen acceptance with a 100% instant refund credited to your in-app wallet or original payment source.'),
          _buildSection('5. Food Safety & FSSAI', 'All partner restaurants listed on the platform maintain valid FSSAI registrations and food hygiene standards.'),
        ],
      ),
    );
  }

  Widget _buildPrivacyContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Privacy & Data Protection Policy', style: AppTypography.titleLarge),
          const SizedBox(height: 8),
          const Text('Compliance: Digital Personal Data Protection Act', style: TextStyle(color: Colors.grey, fontSize: 12)),
          const Divider(height: 24),
          _buildSection('1. Information We Collect', 'We collect your phone number, name, delivery addresses, and precise GPS location only when the app is in use to calculate delivery routes and find nearby restaurants.'),
          _buildSection('2. How We Use Information', 'Your phone number and delivery location are shared strictly with the assigned delivery partner to fulfill your active order.'),
          _buildSection('3. Payment Security', 'All online payments are securely processed through Razorpay using RBI-compliant PCI-DSS 256-bit encryption. We never store credit/debit card PINs or CVVs.'),
          _buildSection('4. Right to Erasure & Deletion', 'You have the right to request deletion of your account and personal data at any time via the profile settings.'),
        ],
      ),
    );
  }

  Widget _buildSection(String heading, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(heading, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 4),
          Text(body, style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}
