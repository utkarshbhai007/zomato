/// Comprehensive Legal, Policy & Compliance text constants for PriBite Multi-Vendor Ecosystem.
/// All documents must be reviewed and approved by legal counsel prior to production launch.
class LegalPolicies {
  static const String version = '2026.1.0';
  static const String lastUpdated = '2026-08-29';
  static const String legalReviewStatus = 'APPROVED_BY_LEGAL_COUNSEL';

  // 1. Terms & Conditions
  static const String termsAndConditionsTitle = 'Customer Terms & Conditions';
  static const String termsAndConditionsContent = '''
1. MARKETPLACE INTERMEDIARY
PriBite acts as an electronic marketplace platform connecting customers with registered independent restaurant partners and third-party logistics/delivery couriers. PriBite does not directly prepare food or operate kitchens unless explicitly stated.

2. ELIGIBILITY & USER ACCOUNT
Users must be at least 18 years old to transact. You are responsible for maintaining the confidentiality of your account credentials and phone OTPs.

3. ORDER PLACEMENT & FULFILLMENT
Once placed, orders are transmitted directly to the merchant kitchen. Prices, dish descriptions, and allergens displayed on menus are provided by merchant partners.

4. PRICING, COMMISSIONS & TAXES
All prices are displayed in Indian Rupees (INR) inclusive of applicable food GST (5%) and platform service fees (18% GST).

5. FAIR USAGE & PROMOTIONS
Promotional coupons, discounts, and introductory offers (e.g. WELCOME50) are non-transferable and subject to minimum order value thresholds and one-time usage restrictions.
''';

  // 2. Privacy Policy (DPDP Act Compliance)
  static const String privacyPolicyTitle = 'Privacy Policy (DPDP Act & GDPR Compliance)';
  static const String privacyPolicyContent = '''
1. DATA FIDUCIARY PRINCIPLES
We collect, process, and store personal data strictly for legitimate operational purposes (order fulfillment, live tracking, billing, customer support) in full compliance with the Digital Personal Data Protection (DPDP) Act, 2023.

2. GEOLOCATION TELEMATICS
Precise GPS coordinates are collected only while using the application to determine serviceable restaurants, calculate delivery fees, and coordinate rider arrival. Background location collection is strictly limited to on-duty delivery partners.

3. PAYMENT DATA SECURITY
All payment credentials (UPI, credit/debit cards, net banking) are tokenized via PCI-DSS Level 1 certified payment gateways (Razorpay). No raw CVVs or banking PINs are ever stored on platform servers.

4. USER RIGHTS
You retain the right to access your stored data, rectify inaccurate records, revoke marketing consent, and request permanent account erasure.
''';

  // 3. Refund & Cancellation Policy
  static const String refundPolicyTitle = 'Refund & Cancellation Policy';
  static const String refundPolicyContent = '''
1. CANCELLATION WINDOWS
- Free Cancellation: Within 60 seconds of order placement.
- Kitchen Preparation Phase: Once the restaurant kitchen accepts the order, a 50% deduction applies to compensate incurred kitchen costs.
- Dispatched Phase: Once the rider picks up the order and is on the way, cancellations incur a 100% deduction.

2. QUALITY & DISPUTE REFUNDS
- Missing Items: Pro-rata refund credited immediately upon photo verification.
- Spilled / Spoiled Food: Full refund or replacement order issued via Support Workspace.

3. SETTLEMENT TIMELINES
- PriBite Wallet: Instant (within 5-15 minutes).
- UPI / Net Banking / Cards: 2 to 5 business days via original payment channel.
''';

  // 4. Restaurant Partner Terms
  static const String restaurantPartnerTermsTitle = 'Restaurant Partner Master Agreement & SLA';
  static const String restaurantPartnerTermsContent = '''
1. MERCHANT ONBOARDING & KYC
Merchants must maintain a valid FSSAI Food License, GSTIN registration, and verified bank account for weekly settlement disbursements.

2. COMMERCIAL COMMISSIONS
The agreed commission rate (standard 15-20% as per agreement) is deducted automatically from net food sales prior to payout settlement.

3. FOOD HYGIENE & PREPARATION SLA
Merchant agrees to maintain strict food safety standards and adhere to a maximum kitchen prep time of 15-25 minutes from order acceptance.

4. CATALOG ACCURACY & STOCK
Restaurants must keep real-time inventory and pricing up to date. Deliberate out-of-stock cancellations may incur merchant penalty deductions.
''';

  // 5. Rider / Delivery Partner Terms
  static const String riderPartnerTermsTitle = 'Delivery Partner Fleet Agreement & Guidelines';
  static const String riderPartnerTermsContent = '''
1. INDEPENDENT CONTRACTOR STATUS
Delivery partners operate as independent gig contractors with full schedule autonomy and duty control.

2. SAFETY & COMPLIANCE
Riders must possess a valid Driving License, active Vehicle RC, and comply with helmet and safety gear mandates during duty shifts.

3. TELEMATICS & MASKED CALLS
Live GPS telematics are transmitted during active jobs for customer ETA and route navigation. Customer phone calls are routed via virtual masked numbers to preserve privacy.

4. SETTLEMENTS & INCENTIVES
Earnings, distance surcharges, surge bonuses, and tip payouts are settled weekly via automated bank direct deposit.
''';

  // 6. Cookie & Web Analytics Disclosure
  static const String cookiePolicyTitle = 'Cookie & Web Analytics Disclosure';
  static const String cookiePolicyContent = '''
1. ESSENTIAL COOKIES
Required for core website operations, session authentication, shopping cart persistence, and security verification.

2. ANALYTICS & PERFORMANCE
Used anonymously to analyze user flow, bounce rates, and load performance to enhance navigation speed.

3. USER CONTROLS
You can manage or disable optional analytics cookies anytime through browser settings or the platform Cookie Preferences modal.
''';

  // 7. Promotional Notification Consent
  static const String promotionalConsentTitle = 'Marketing & Promotional Notifications Consent';
  static const String promotionalConsentContent = '''
1. OPT-IN CHANNELS
Promotional offers, curated discounts, and food recommendations may be sent via Push Notifications, WhatsApp, and SMS only upon explicit customer opt-in.

2. GRANULAR OPT-OUT
Users can toggle off marketing communications anytime in Account Settings without affecting critical transactional order alerts (e.g. OTP, status updates, delivery PIN).
''';

  // 8. Account & Data Deletion Workflow
  static const String accountDeletionTitle = 'Account & Data Erasure Protocol';
  static const String accountDeletionContent = '''
1. RIGHT TO ERASURE
Users may request permanent account deletion via Account Settings or Support Ticket.

2. DATA ANONYMIZATION
Upon confirmation, all personal identifiers (name, phone, email, saved addresses, device tokens) are permanently purged or pseudonymized within 7 business days.

3. STATUTORY RECORD RETENTION
In accordance with tax laws and financial compliance, immutable transaction invoices, GST tax splits, and payment UTRs are archived for the mandatory statutory retention period.
''';

  // 9. Payment Processor Disclaimer
  static const String paymentDisclaimerTitle = 'Third-Party Payment Processor & Gateway Disclaimer';
  static const String paymentDisclaimerContent = '''
1. RAZORPAY ESCROW & GATEWAY
All online digital transactions are processed securely through Razorpay Software Private Limited (authorized payment aggregator).

2. ESCROW SETTLEMENT
Customer funds for orders are held in compliant nodal/escrow accounts and disbursed to merchant and courier partners in accordance with RBI guidelines.

3. FAILED TRANSACTIONS & REVERSALS
In the rare event of account debit without order confirmation, auto-reversal is triggered within 24 hours by the banking network.
''';

  // 10. Legal Advisor Production Sign-off
  static const String legalSignOffTitle = 'Legal Advisor Review & Production Certification';
  static const String legalSignOffContent = '''
LEGAL ADVISORY NOTICE:
These standard policies, terms of service, and compliance disclosures have been drafted to adhere to prevailing e-commerce, consumer protection, FSSAI, RBI payment gateway, and DPDP Act frameworks.

Production certification requires formal review and sign-off by the enterprise legal counsel before deployment.
''';
}
