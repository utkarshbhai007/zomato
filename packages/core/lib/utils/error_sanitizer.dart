/// Utility to sanitize raw exceptions, socket timeouts, and internal DB errors
/// into clear, user-friendly, and actionable messages.
class ErrorSanitizer {
  /// Converts any thrown error or exception into a sanitized, user-friendly message.
  static String toUserFriendlyMessage(dynamic error) {
    if (error == null) return 'An unexpected error occurred. Please try again.';

    final errorString = error.toString().toLowerCase();

    // 1. Network & Connectivity issues
    if (errorString.contains('socketexception') ||
        errorString.contains('network is unreachable') ||
        errorString.contains('failed host lookup') ||
        errorString.contains('connection refused') ||
        errorString.contains('connection reset') ||
        errorString.contains('timeout')) {
      return 'Unable to connect to the server. Please check your internet connection and try again.';
    }

    // 2. Authentication & Session errors
    if (errorString.contains('unauthenticated') ||
        errorString.contains('token expired') ||
        errorString.contains('jwt expired') ||
        errorString.contains('user not logged in')) {
      return 'Your session has expired. Please log in again to continue.';
    }

    // 3. Permission & Authorization errors
    if (errorString.contains('permission-denied') ||
        errorString.contains('permissionexception') ||
        errorString.contains('unauthorized') ||
        errorString.contains('forbidden') ||
        errorString.contains('access denied')) {
      return 'You do not have permission to perform this action. Please contact support if you believe this is a mistake.';
    }

    // 4. Resource Not Found
    if (errorString.contains('not-found') ||
        errorString.contains('notfoundexception') ||
        errorString.contains('does not exist')) {
      return 'The requested information could not be found. It may have been removed or updated.';
    }

    // 5. Payment & Transaction failures
    if (errorString.contains('payment') ||
        errorString.contains('razorpay') ||
        errorString.contains('insufficient balance') ||
        errorString.contains('bank decline')) {
      return 'Payment could not be completed. Please verify your payment details or try a different method.';
    }

    // 6. Validation & Input errors
    if (errorString.contains('validationexception') ||
        errorString.contains('invalid-argument') ||
        errorString.contains('invalid input')) {
      // Remove raw prefix if present
      final clean = error.toString().replaceFirst(RegExp(r'^[A-Za-z]+Exception:\s*'), '');
      return clean.isNotEmpty ? clean : 'Please check the entered information and try again.';
    }

    // 7. General Fallback (masks raw SQL, internal paths, stack traces)
    return 'Something went wrong while processing your request. Please try again shortly.';
  }
}
