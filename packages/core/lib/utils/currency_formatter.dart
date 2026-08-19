import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

/// Formatter for currency calculations and displays using integer minor units (paise).
class CurrencyFormatter {
  /// Convert minor units (paise) to formatted currency string (e.g. ₹150.00)
  static String formatMinor(int minorAmount, {String symbol = AppConstants.defaultCurrencySymbol, int decimalDigits = 2}) {
    final double majorAmount = minorAmount / 100.0;
    final formatter = NumberFormat.currency(
      symbol: symbol,
      decimalDigits: decimalDigits,
    );
    return formatter.format(majorAmount);
  }

  /// Convert major units (e.g. 150.50) to minor units integer (15050 paise)
  static int toMinor(double majorAmount) {
    return (majorAmount * 100).round();
  }

  /// Convert minor units integer (15050 paise) to major units double (150.50)
  static double toMajor(int minorAmount) {
    return minorAmount / 100.0;
  }
}
