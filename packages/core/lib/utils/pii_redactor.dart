/// Utility for masking Personally Identifiable Information (PII) and sensitive financial identifiers
/// in customer receipts, support logs, audit records, and client views.
class PiiRedactor {
  /// Masks phone number leaving prefix and last 4 digits visible
  /// Example: "+919876543210" -> "+91 98****3210"
  static String maskPhoneNumber(String? phone) {
    if (phone == null || phone.isEmpty) return '';
    final cleaned = phone.replaceAll(RegExp(r'[\s-]'), '');
    if (cleaned.length < 6) return '******';

    String prefix = '';
    String digits = cleaned;
    if (cleaned.startsWith('+')) {
      final nonPlusDigits = cleaned.substring(1);
      if (nonPlusDigits.length > 10) {
        final countryCodeLen = nonPlusDigits.length - 10;
        prefix = '+${nonPlusDigits.substring(0, countryCodeLen)} ';
        digits = nonPlusDigits.substring(countryCodeLen);
      }
    }

    if (digits.length <= 4) {
      return '$prefix****$digits';
    }

    final first2 = digits.substring(0, 2);
    final last4 = digits.substring(digits.length - 4);
    return '$prefix$first2****$last4';
  }

  /// Masks email address leaving first letter and domain visible
  /// Example: "customer@pribite.com" -> "c****r@pribite.com"
  static String maskEmail(String? email) {
    if (email == null || !email.contains('@')) return '******';
    final parts = email.split('@');
    final name = parts[0];
    final domain = parts[1];

    if (name.length <= 2) {
      return '${name[0]}*@$domain';
    }

    return '${name[0]}****${name[name.length - 1]}@$domain';
  }

  /// Masks 12-digit Indian Aadhaar number
  /// Example: "123456789012" -> "XXXX-XXXX-9012"
  static String maskAadhaar(String? aadhaar) {
    if (aadhaar == null || aadhaar.isEmpty) return '';
    final cleaned = aadhaar.replaceAll(RegExp(r'[\s-]'), '');
    if (cleaned.length != 12) return 'XXXX-XXXX-XXXX';

    return 'XXXX-XXXX-${cleaned.substring(8)}';
  }

  /// Masks 10-digit Indian PAN number
  /// Example: "ABCDE1234F" -> "XXXXX1234X"
  static String maskPan(String? pan) {
    if (pan == null || pan.isEmpty) return '';
    final cleaned = pan.trim().toUpperCase();
    if (cleaned.length != 10) return 'XXXXXXXXXX';

    return 'XXXXX${cleaned.substring(5, 9)}X';
  }

  /// Masks Bank Account Number leaving only the last 4 digits
  /// Example: "987654321098" -> "XXXXXX1098"
  static String maskBankAccount(String? account) {
    if (account == null || account.isEmpty) return '';
    final cleaned = account.replaceAll(RegExp(r'[\s-]'), '');
    if (cleaned.length < 5) return '******';

    final last4 = cleaned.substring(cleaned.length - 4);
    return '${'X' * (cleaned.length - 4)}$last4';
  }

  /// Recursively scrubs PII fields in a map before persistence or logging
  static Map<String, dynamic> scrubPiiFields(Map<String, dynamic> map) {
    final scrubbed = Map<String, dynamic>.from(map);

    for (final entry in map.entries) {
      final key = entry.key.toLowerCase();
      final val = entry.value;

      if (val is String) {
        if (key.contains('phone') || key.contains('mobile')) {
          scrubbed[entry.key] = maskPhoneNumber(val);
        } else if (key.contains('email')) {
          scrubbed[entry.key] = maskEmail(val);
        } else if (key.contains('aadhaar')) {
          scrubbed[entry.key] = maskAadhaar(val);
        } else if (key.contains('pan')) {
          scrubbed[entry.key] = maskPan(val);
        } else if (key.contains('accountnumber') || key.contains('bankaccount')) {
          scrubbed[entry.key] = maskBankAccount(val);
        }
      } else if (val is Map<String, dynamic>) {
        scrubbed[entry.key] = scrubPiiFields(val);
      }
    }

    return scrubbed;
  }
}
